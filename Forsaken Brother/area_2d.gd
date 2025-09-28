extends Area2D

func _on_body_entered(body: Node) -> void:
	get_tree().change_scene_to_file("res://final.tscn")
	if body is CharacterBody2D:
		get_tree().change_scene_to_file("res://final.tscn")
