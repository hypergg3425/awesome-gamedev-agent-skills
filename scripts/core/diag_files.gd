class_name DiagFiles
extends RefCounted
## Plain file helpers for the diagnostics log: append with size-based rotation, tail reading, pruning. All static, no autoload needed (tested).

## Appends `text` (one or more lines) to `path`; first rotates `path` -> path.1 -> ... -> path.(keep-1) when it is larger than `max_bytes`.
static func append(path: String, text: String, max_bytes: int, keep: int) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if FileAccess.file_exists(path) and _size(path) + text.length() > max_bytes:
		rotate(path, keep)
	var f := FileAccess.open(path, FileAccess.READ_WRITE) if FileAccess.file_exists(path) else FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_string(text)
	f.close()

static func _size(path: String) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return 0
	var n := f.get_length()
	f.close()
	return n

## Shifts path.(n-1) -> path.n, ..., path -> path.1; the oldest file is dropped. `keep` counts the live file too.
static func rotate(path: String, keep: int) -> void:
	var oldest := keep - 1
	if oldest < 1:
		DirAccess.remove_absolute(path)
		return
	if FileAccess.file_exists("%s.%d" % [path, oldest]):
		DirAccess.remove_absolute("%s.%d" % [path, oldest])
	for i in range(oldest - 1, 0, -1):
		if FileAccess.file_exists("%s.%d" % [path, i]):
			DirAccess.rename_absolute("%s.%d" % [path, i], "%s.%d" % [path, i + 1])
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".1")

## The last `max_lines` lines of a text file ("" when missing).
static func tail(path: String, max_lines: int) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var lines := FileAccess.get_file_as_string(path).split("\n")
	var from := maxi(0, lines.size() - max_lines)
	return "\n".join(lines.slice(from))

## Deletes the oldest files whose name starts with `prefix` in `dir`, keeping the newest `keep`.
static func prune(dir: String, prefix: String, keep: int) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	var names: Array = []
	for f in da.get_files():
		if f.begins_with(prefix):
			names.append(f)
	names.sort()
	while names.size() > keep:
		DirAccess.remove_absolute("%s/%s" % [dir, names.pop_front()])
