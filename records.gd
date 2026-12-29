extends RefCounted

const MAX_COUNT = 9007199254740991
var best_round := 0
var best_score := 0
var total_kills := 0
var longest := 0.0
var top := []
var _path: String

func _init(path = "user://records.json"):
	_path = ProjectSettings.globalize_path(path)
	for suffix in ["", ".bak"]:
		var data = _read(_path + suffix)
		if data.is_empty():
			continue
		best_round = int(data.best_round)
		best_score = int(data.best_score)
		total_kills = int(data.total_kills)
		longest = float(data.longest)
		top = data.top
		top.sort_custom(_better)
		break

func _number(value, integer = true):
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	return value >= 0 and value <= MAX_COUNT and (not integer or floor(value) == value)

func _valid(row):
	return row is Dictionary and _number(row.get("score")) and _number(row.get("round")) \
		and _number(row.get("kills")) and _number(row.get("seconds"), false) \
		and row.get("difficulty") in ["Casual", "Normal", "Hardcore"]

func _read(path):
	if not FileAccess.file_exists(path):
		return {}
	var file = FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() > 65536:
		return {}
	var parser = JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {}
	var data = parser.data
	if not data is Dictionary or data.get("version") != 1 or not data.get("top") is Array:
		return {}
	if data.top.size() > 10 or not _number(data.get("best_round")) or not _number(data.get("best_score")) \
			or not _number(data.get("total_kills")) or not _number(data.get("longest"), false):
		return {}
	for row in data.top:
		if not _valid(row) or row.round > data.best_round or row.score > data.best_score \
				or row.kills > data.total_kills or row.seconds > data.longest:
			return {}
		for field in ["score", "round", "kills"]:
			row[field] = int(row[field])
	return data

func _better(a, b):
	for field in ["score", "round", "kills", "seconds"]:
		if a[field] != b[field]:
			return a[field] > b[field]
	return false

func submit(score, round_number, kills, seconds, difficulty) -> bool:
	var row = {"score":score, "round":round_number, "kills":kills, "seconds":seconds, "difficulty":difficulty}
	if not _valid(row) or total_kills + kills > MAX_COUNT:
		return false
	best_round = maxi(best_round, round_number)
	best_score = maxi(best_score, score)
	total_kills += int(kills)
	longest = maxf(longest, seconds)
	top.append(row)
	top.sort_custom(_better)
	if top.size() > 10:
		top.pop_back()
	return _save()

func _save() -> bool:
	var pending = _path + ".tmp"
	var file = FileAccess.open(pending, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify({"version":1, "best_score":best_score, "best_round":best_round,
		"total_kills":total_kills, "longest":longest, "top":top}, "", true, true))
	file.close()
	if _read(pending).is_empty():
		return false
	# Never rotate a damaged primary over the last known good copy.
	if not _read(_path).is_empty():
		if DirAccess.rename_absolute(_path, _path + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(pending, _path) == OK
