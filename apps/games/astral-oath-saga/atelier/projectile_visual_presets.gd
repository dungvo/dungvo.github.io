extends RefCounted
## PROPOSED presentation-only presets; no combat rules.
const SCHEMA_VERSION := 1

static func get_preset(id: String) -> Dictionary:
	match id:
		"fire":
			return {"arc_height": 135.0, "window": 0.28, "samples": 16, "width": 12.0, "tint": Color("#ff8844"), "impact_spread": PI * 0.7, "impact_primitive": "ember", "secondary_stride": 3, "secondary_scale": 0.65, "secondary_opacity": 0.45}
		"ice":
			return {"arc_height": 65.0, "window": 0.12, "samples": 8, "width": 5.0, "tint": Color("#9eeeff"), "impact_spread": PI * 0.45, "impact_primitive": "crystal", "secondary_stride": 4, "secondary_scale": 0.8, "secondary_opacity": 0.3}
		"piercing":
			return {"arc_height": 15.0, "window": 0.35, "samples": 12, "width": 3.0, "tint": Color("#ffe3a1"), "impact_spread": PI * 0.12, "impact_primitive": "line"}
	return {}

static func validate(preset: Dictionary) -> bool:
	for key in ["arc_height", "window", "samples", "width", "tint", "impact_spread"]:
		if not preset.has(key):
			return false
	for key in ["arc_height", "window", "width", "impact_spread"]:
		var number = preset[key]
		if typeof(number) != TYPE_FLOAT and typeof(number) != TYPE_INT:
			return false
		if not is_finite(float(number)):
			return false
	if typeof(preset.samples) != TYPE_INT or typeof(preset.tint) != TYPE_COLOR:
		return false
	if not preset.get("impact_primitive", "line") in ["line", "ember", "crystal"]:
		return false
	# Optional composite layer parameters must be safe before rendering.
	var stride = preset.get("secondary_stride", 3)
	if typeof(stride) != TYPE_INT or stride < 1 or stride > 18:
		return false
	for key in ["secondary_scale", "secondary_opacity"]:
		var value = preset.get(key, 0.65 if key == "secondary_scale" else 0.45)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			return false
		if not is_finite(float(value)) or value < 0.0 or value > 1.0:
			return false
	return preset.arc_height >= 0.0 and preset.window > 0.0 and preset.window <= 1.0 and preset.samples >= 2 and preset.samples <= 64 and preset.width > 0.0 and preset.impact_spread > 0.0 and preset.impact_spread <= TAU
