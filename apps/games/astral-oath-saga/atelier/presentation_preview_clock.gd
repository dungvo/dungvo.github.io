extends RefCounted
## PROPOSED Lab adapter: presentation only, no combat callbacks.
const Presets = preload("presentation_presets_v1.gd")
var timeline: Resource
var elapsed: float = -1.0

func select(id: String) -> bool:
	var candidate = Presets.make(id)
	if candidate == null or not candidate.is_valid():
		return false
	timeline = candidate
	elapsed = -1.0
	return true

func advance(delta: float) -> Array[int]:
	var empty: Array[int] = []
	if timeline == null or not is_finite(delta) or delta < 0.0:
		return empty
	var next: float = minf(timeline.total(), maxf(0.0, elapsed) + delta)
	var events: Array[int] = timeline.crossed_starts(elapsed, next)
	elapsed = next
	return events

func phase() -> int:
	if timeline == null:
		return -1
	return timeline.phase_at(elapsed)

func finished() -> bool:
	return timeline != null and elapsed >= timeline.total()
