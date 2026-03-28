@abstract 
class_name GameView
extends Node

var model: GameModel

func _on_update_representation() -> void:
	call_deferred("update_representation")

@abstract func update_representation() -> void
