class_name MapImportPanel
extends RefCounted
## Editor card: pick the map set a new scenario is built on and import a GeoJSON map into user://maps (see MapImportLoader).
## The file picker is a FileDialog rooted in user://imports on touch devices (the only folder an Android app can always read)
## and on the whole file system on desktop.

const IMPORT_DIR := "user://imports"

## Adds the card to `parent`. `host` is the editor Control (dialog parent, scene reload).
static func build(parent: Control, host: Control) -> void:
	var card := Sheet.card(parent)
	Sheet.header(card, Loc.t("ED_MAP_SET"))
	var sets: Array = ["classic", "extended"]
	sets.append_array(MapImportLoader.list_sets())
	var cur := Defs.map_set
	var h := HBoxContainer.new()
	var l := UI.label(Loc.t("ED_MAP_SET_CURRENT"), "Small")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(150, 46)
	o.clip_text = true
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in sets.size():
		o.add_item(str(sets[i]), i)
		if str(sets[i]) == cur:
			o.select(i)
	o.item_selected.connect(func(i: int) -> void:
		var pick: String = str(sets[i])
		if pick != Defs.map_set:
			Dialogs.confirm(host, Loc.t("ED_MAP_SET"), Loc.t("ED_MAP_SET_Q"), func() -> void: switch_to(host, pick))
		else:
			o.select(sets.find(cur)))
	h.add_child(o)
	card.add_child(h)
	card.add_child(UI.label(Loc.t("ED_IMPORT_HINT"), "Tiny", -1, true))
	card.add_child(UI.button(Loc.t("ED_IMPORT_MAP"), func() -> void: pick_file(host), "", "load"))

## Starts a fresh scenario on `set_id` (the scene reloads so the map view picks up the new geometry).
static func switch_to(host: Control, set_id: String) -> void:
	Defs.use_map_set(set_id)
	EditorState.new_scenario = true
	EditorState.edit_id = ""
	host.get_tree().reload_current_scene()

static func pick_file(host: Control) -> void:
	DirAccess.make_dir_recursive_absolute(IMPORT_DIR)
	var fd := FileDialog.new()
	fd.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	fd.access = FileDialog.ACCESS_USERDATA if Layout.is_touch_device() else FileDialog.ACCESS_FILESYSTEM
	fd.use_native_dialog = false
	fd.filters = PackedStringArray(["*.geojson ; GeoJSON", "*.json ; JSON"])
	fd.title = Loc.t("ED_IMPORT_MAP")
	fd.current_dir = IMPORT_DIR if fd.access == FileDialog.ACCESS_USERDATA else OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	fd.size = Vector2i(720, 320)
	fd.file_selected.connect(func(path: String) -> void:
		fd.queue_free()
		run_import(host, path))
	fd.canceled.connect(fd.queue_free)
	host.add_child(fd)
	fd.popup_centered()

static func run_import(host: Control, path: String) -> void:
	var r := MapImportLoader.import_file(path)
	var lines: Array = []
	for m in r.get("errors", []):
		lines.append("- " + describe(str(m)))
	for m in r.get("warnings", []):
		lines.append("~ " + describe(str(m)))
	if not bool(r["ok"]):
		Dialogs.info(host, Loc.t("ED_IMPORT_FAILED"), "\n".join(lines.slice(0, 14)))
		return
	var summary := Loc.tf("ED_IMPORT_DONE", {"id": r["id"], "n": r["provinces"]})
	if not lines.is_empty():
		summary += "\n" + "\n".join(lines.slice(0, 10))
	Dialogs.confirm(host, Loc.t("ED_IMPORT_MAP"), summary + "\n\n" + Loc.t("ED_IMPORT_USE_Q"), func() -> void: switch_to(host, str(r["id"])))

## "IMP_ERR_X:detail" -> localised text followed by the detail.
static func describe(msg: String) -> String:
	var i := msg.find(":")
	var key := msg if i < 0 else msg.substr(0, i)
	var detail := "" if i < 0 else msg.substr(i + 1)
	var txt := Loc.t(key)
	return txt if detail == "" else "%s (%s)" % [txt, detail]
