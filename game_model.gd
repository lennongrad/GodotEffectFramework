@abstract
class_name GameModel
extends Object

@abstract func get_prefab() -> PackedScene

func _create_view() -> GameView:
	if view == null:
		view = get_prefab().instantiate()
		view.model = self
		update_representation.emit()
		return view
	return null

var view: GameView = null:
	set(value):
		view = value
		
		# reset signal to work with current view
		if view.has_method("_on_update_representation"):
			update_representation.connect(view._on_update_representation)
			Match.update_models.connect(view._on_update_representation)
		if view.has_method("_on_die"):
			die.connect(view._on_die)

signal update_representation()
signal die()
signal click(target_type: String, identity: GameModel)

var statuses: Array[StatusModel] = []
var is_dead = false

func _init() -> void:
	click.connect(Match.add_target)

func death() -> void:
	is_dead = true
	die.emit()

func add_status(status_template: StatusTemplate, degree: int, effect_context: EffectContext) -> void:
	if effect_context.is_spoof:
		return
	
	for status: StatusModel in statuses:
		if status.status_template == status_template and status_template.stackable_type == 1:
			status.degree += degree
			update_representation.emit()
			return
	
	var new_status := StatusModel.new()
	new_status.status_template = status_template
	new_status.degree = degree
	statuses.push_back(new_status)
	
	update_representation.emit()

func spoof_trigger(event: String, effect_context: EffectContext) -> Variant:
	effect_context.is_spoof = true
	effect_context.variable_qualities["spoof_value"] = null
	await trigger(event, effect_context)
	return effect_context.variable_qualities["spoof_value"]

func trigger(event: String, effect_context: EffectContext) -> void:
	for status: StatusModel in statuses:
		await status.trigger(event, effect_context)

func _to_string() -> String:
	return "{0}: {1}".format([get_script().resource_path, str(statuses)])
