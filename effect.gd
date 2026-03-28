@abstract
class_name Effect
extends Object

@abstract func use_effect(context: EffectContext) -> void

var qualities: Dictionary = {}

func get_qualities_schema() -> Array[String]: return []
func get_qualities_optional_schema() -> Array[String]: return []
func get_qualities_valid_types() -> Dictionary[String, Array]: return {}

func validate_quality(key: String, effect_context: EffectContext) -> bool:
	if key in effect_context.overridden_qualities or key in qualities:
		return true
	
	return false

func get_quality(key: String, effect_context: EffectContext, default=null) -> Variant:
	validate_quality(key, effect_context)
	
	var base_quality = null
	
	if key in qualities:
		base_quality = qualities[key]
	
	if key in effect_context.overridden_qualities:
		base_quality = effect_context.overridden_qualities[key]
	
	if key in effect_context.variable_qualities:
		base_quality = effect_context.variable_qualities[key]
	
	if base_quality == null:
		assert(default != null, "No default value given for optional quality {0}".format([key]))
		base_quality = default
	
	if "{0}_add".format([key]) in effect_context.variable_qualities:
		base_quality += effect_context.variable_qualities["{0}_add".format([key])]
	if "{0}_mult".format([key]) in effect_context.variable_qualities:
		base_quality *= effect_context.variable_qualities["{0}_mult".format([key])]
	
	return base_quality

func validate() -> void:
	var name: String = get_script().resource_path
	for quality: String in get_qualities_schema():
		assert(quality in qualities, "Missed quality {0} in {1}".format([quality, name]))
	for quality: String in qualities:
		assert(quality in get_qualities_schema() or quality in get_qualities_optional_schema(), "Invalid quality {0} in {1}".format([quality, name]))

func get_target(context: EffectContext) -> Array[GameModel]:
	var target_conditions = get_quality("target_conditions", context)
	assert(target_conditions != null)
	assert("target_type" in target_conditions)
	
	var target_type = target_conditions["target_type"]
	
	if not context.is_spoof and target_type == "target":
		assert("target_variety" in target_conditions)
		
		var requested_target_data := RequestedTargetData.new()
		requested_target_data.number = 1
		requested_target_data.target_type = target_conditions["target_variety"]
		Match.request_targets(requested_target_data)
		var targets = await Match.chosen_targets
		return targets
	
	var arr: Array[GameModel] = []
	match target_type:
		"target":
			if context.variable_qualities["all_enemies"].size() > context.variable_qualities["target_index"] and context.variable_qualities["target_index"] != -1: 
				arr.push_back(context.variable_qualities["all_enemies"][context.variable_qualities["target_index"]])
		"owner":
			arr.push_back(get_owner(context))
		"all_enemies":
			for enemy in context.variable_qualities["all_enemies"]:
				arr.push_back(enemy) 
		"player": 
			arr.push_back(context.variable_qualities["player"])
		"saved":
			assert("saved_targets" in context.variable_qualities)
			arr = context.variable_qualities["saved_targets"]
	return arr

func get_owner(context: EffectContext) -> GameModel:
	if "owner_block" in context.variable_qualities:
		return get_quality("owner_block", context)
	if "owner_card" in context.variable_qualities:
		return get_quality("owner_card", context)
	assert(context.is_spoof)
	return null
