extends RefCounted
## PROPOSED presentation timing presets; fresh Resource per request.
const Timeline = preload("presentation_timeline_v1.gd")
const PROFILES = {
	"blade": [0.5, 0.25, 0.0, 0.25, 0.75],
	"bow": [0.75, 0.125, 0.5, 0.125, 0.5],
	"spell": [1.0, 0.5, 0.25, 0.75, 0.5],
}

static func make(id: String) -> Resource:
	if not PROFILES.has(id):
		return null
	var values: Array = PROFILES[id]
	var t = Timeline.new()
	t.anticipation = values[0]
	t.cast = values[1]
	t.travel = values[2]
	t.impact = values[3]
	t.recovery = values[4]
	return t

static func ids() -> Array:
	return PROFILES.keys()
