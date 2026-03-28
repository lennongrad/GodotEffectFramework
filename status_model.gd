class_name StatusModel
extends GameModel

static var prefab: PackedScene
func get_prefab() -> PackedScene:
	if prefab == null:
		prefab = preload("res://scenes/characters/Status.tscn")
	return prefab

var degree: int:
	set(value):
		degree = value
		update_representation.emit()
var status_template: StatusTemplate:
	set(value):
		status_template = value
		update_representation.emit()

func trigger(event: String, effect_context: EffectContext) -> void:
	super.trigger(event, effect_context)
	
	effect_context.variable_qualities["status_degree"] = degree
	if event in status_template.triggers:
		var trigger_effects = status_template.triggers[event]
		for effect: Effect in trigger_effects:
			await effect.use_effect(effect_context)
