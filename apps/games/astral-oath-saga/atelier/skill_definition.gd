extends Resource
const VERSION = 1
const ELEMENTS = ["Trăng", "Lửa", "Băng", "Lôi", "Thánh", "Song nguyệt"]
const FORMS = ["Kiếm khí", "Xạ kích", "Pháp trận"]
const COLORS = [
	Color("9abaff"),
	Color("ff883c"),
	Color("73e9ff"),
	Color("ca89ff"),
	Color("ffdc8a"),
	Color("a0c5ff")
]
const LIMITS = {
	"intensity": [30, 140], "size_pct": [55, 115], "density": [0, 120], "duration_ms": [800, 5000]
}
@export_range(0, 2) var form := 0
@export_range(0, 5) var element := 0
@export var intensity := 100
@export var size_pct := 100
@export var density := 85
@export var duration_ms := 3600


func configure(shape: int, kind: int):
	if shape < 0 or shape >= FORMS.size() or kind < 0 or kind >= ELEMENTS.size():
		return self
	form = shape
	element = kind
	duration_ms = [3600, 2500, 4200, 1800, 3800, 3300][kind]
	return self


func config():
	var result = {"version": VERSION, "form": form, "element": element}
	for key in LIMITS:
		result[key] = get(key)
	return result


func restore(data):
	if not data is Dictionary:
		return false
	var version = data.get("version")
	if not (version is int or version is float) or version != VERSION:
		return false
	var bounds = LIMITS.duplicate()
	bounds.form = [0, FORMS.size() - 1]
	bounds.element = [0, ELEMENTS.size() - 1]
	for key in bounds:
		var v = data.get(key)
		if (
			not (v is float or v is int)
			or not is_finite(v)
			or v < bounds[key][0]
			or v > bounds[key][1]
			or int(v) != v
		):
			return false
	for key in bounds:
		set(key, int(data[key]))
	return true


func slot():
	return "user://skill_%d_%d.json" % [form, element]


func save_slot():
	var file = FileAccess.open(slot(), FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify(config()))
	file.flush()
	return file.get_error() == OK


func load_slot():
	if not FileAccess.file_exists(slot()):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(slot()))
	return (
		data is Dictionary
		and data.get("form") == form
		and data.get("element") == element
		and restore(data)
	)


func variants():
	var batch = []
	for i in ELEMENTS.size():
		var next = duplicate().configure(form, i)
		next.duration_ms = clampi(
			roundi(
				(
					next.duration_ms
					* float(duration_ms)
					/ [3600, 2500, 4200, 1800, 3800, 3300][element]
				)
			),
			800,
			5000
		)
		batch.append(next.config())
	return batch
