extends Resource
## Presentation-only timeline. Never resolves combat or damage.
@export var schema_version: int = 1
@export_range(0.0, 10.0) var anticipation: float = 0.35
@export_range(0.0, 10.0) var cast: float = 0.40
@export_range(0.0, 10.0) var travel: float = 0.80
@export_range(0.0, 10.0) var impact: float = 0.50
@export_range(0.0, 10.0) var recovery: float = 2.0

func durations() -> Array[float]:
	return [anticipation, cast, travel, impact, recovery]

func is_valid() -> bool:
	if schema_version != 1:
		return false
	for duration in durations():
		if not is_finite(duration) or duration < 0.0 or duration > 10.0:
			return false
	return total() > 0.0

func total() -> float:
	return anticipation + cast + travel + impact + recovery

## Half-open phases; zero-duration phases are skipped. -1 means invalid or finished.
func phase_at(seconds: float) -> int:
	if not is_valid() or not is_finite(seconds) or seconds < 0.0:
		return -1
	var boundary := 0.0
	var values := durations()
	for i in range(values.size()):
		boundary += values[i]
		if seconds < boundary:
			return i
	return -1

## Return phase starts crossed by a frame, including simultaneous starts.
## Pass a negative previous time on the first frame to include time zero.
func crossed_starts(previous: float, current: float) -> Array[int]:
	var result: Array[int] = []
	if not is_valid() or not is_finite(previous) or not is_finite(current) or current <= previous:
		return result
	var boundary := 0.0
	var values := durations()
	for i in range(values.size()):
		if values[i] > 0.0 and previous < boundary and boundary <= current:
			result.append(i)
		boundary += values[i]
	return result
