extends Camera2D

@export var player1_path: NodePath
@export var player2_path: NodePath
@export var active_player: int = 1  # 1 = player1, 2 = player2

@onready var player1: Node2D = get_node(player1_path)
@onready var player2: Node2D = get_node(player2_path)

# Configuración de zoom
@export var min_zoom: float = 1.0
@export var max_zoom: float = 3.0
@export var zoom_margin: float = 200.0

func _process(delta):
	if not player1 or not player2:
		return

	# --- 1. Posición base: jugador activo ---
	var target = player1 if active_player == 1 else player2
	var target_position = target.global_position

	# --- 2. Calcular límites entre ambos jugadores ---
	var p1 = player1.global_position
	var p2 = player2.global_position

	# Rectángulo que los contiene a ambos
	var min_x = min(p1.x, p2.x)
	var max_x = max(p1.x, p2.x)
	var min_y = min(p1.y, p2.y)
	var max_y = max(p1.y, p2.y)

	var bounding_rect = Rect2(Vector2(min_x, min_y), Vector2(max_x - min_x, max_y - min_y))

	# --- 3. Verificar si ambos caben en pantalla ---
	var screen_size = get_viewport_rect().size / zoom
	var fits_x = bounding_rect.size.x + zoom_margin <= screen_size.x
	var fits_y = bounding_rect.size.y + zoom_margin <= screen_size.y
	var both_fit = fits_x and fits_y

	# --- 4. Ajustar posición ---
	if both_fit:
		# Centrar en el jugador activo
		global_position = lerp(global_position, target_position, 0.1)
	else:
		# Centrar en el punto medio para no perder a ninguno
		var center = (p1 + p2) / 2.0
		global_position = lerp(global_position, center, 0.1)

	# --- 5. Ajustar zoom dinámico ---
	var desired_zoom_x = (bounding_rect.size.x + zoom_margin) / screen_size.x
	var desired_zoom_y = (bounding_rect.size.y + zoom_margin) / screen_size.y
	var desired_zoom = max(desired_zoom_x, desired_zoom_y, min_zoom)

	desired_zoom = clamp(desired_zoom, min_zoom, max_zoom)
	zoom = lerp(zoom, Vector2.ONE * desired_zoom, 0.1)
