class_name MissionGate
extends RefCounted
# Pure rule: story outcome is never a substitute for a completed objective.
static func resolve(boss_defeated: bool, alternate_completed: bool, required_alive: bool, team_wiped: bool, deadline_reached: bool) -> Dictionary:
	if team_wiped or not required_alive:
		return {"mission_result": "failed", "objective_id": "", "story_outcome": ""}
	if boss_defeated:
		return {"mission_result": "completed", "objective_id": "defeat_boss", "story_outcome": "victory"}
	if alternate_completed:
		return {"mission_result": "completed", "objective_id": "alternate", "story_outcome": "alternate"}
	if deadline_reached:
		return {"mission_result": "failed", "objective_id": "", "story_outcome": ""}
	return {"mission_result": "pending", "objective_id": "", "story_outcome": ""}

static func can_advance(result: Dictionary) -> bool:
	return result.get("mission_result") == "completed" and result.get("objective_id", "") in ["defeat_boss", "alternate"]
