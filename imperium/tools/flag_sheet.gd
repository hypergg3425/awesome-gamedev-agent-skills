extends Node
## Contact sheets of every country flag per scenario (software rasteriser, works headless).
## Usage: godot --headless --path . res://tools/flag_sheet.tscn -- [out_dir] [scenario_filter]
## Writes <out_dir>/<scenario>_<page>.png and <scenario>_<page>.txt (grid index: row, col, tag, name, flag id, status).
## The bar under each flag is coloured by status: green documented, blue heraldic, amber conventional, grey generated.

const COLS := 10
const PER_PAGE := 60
const FW := 96
const FH := 64
const CW := 108
const CH := 80
const STATUS_COL := {"documented": Color(0.3, 0.8, 0.4), "heraldic": Color(0.35, 0.6, 0.95), "conventional": Color(0.95, 0.7, 0.2), "generated": Color(0.6, 0.6, 0.6)}

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := args[0] if args.size() > 0 else "/tmp/claude-0/flagsheets"
	var only := args[1] if args.size() > 1 else ""
	DirAccess.make_dir_recursive_absolute(dir)
	var scenarios: Dictionary = Defs.all_scenarios()
	var sids: Array = scenarios.keys()
	sids.sort()
	for sid in sids:
		if only != "" and not str(sid).contains(only):
			continue
		var countries: Dictionary = scenarios[sid]["countries"]
		var tags: Array = countries.keys()
		tags.sort()
		var page := 0
		for i in range(0, tags.size(), PER_PAGE):
			_page(countries, tags.slice(i, mini(i + PER_PAGE, tags.size())), "%s/%s_%d" % [dir, sid, page])
			page += 1
		print("%s: %d flags, %d pages" % [sid, tags.size(), page])
	get_tree().quit()

func _page(countries: Dictionary, tags: Array, base: String) -> void:
	var rows := ceili(float(tags.size()) / COLS)
	var sheet := Image.create_empty(CW * COLS, CH * rows, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.1, 0.13, 0.2))
	var index: PackedStringArray = []
	for k in tags.size():
		var c: Dictionary = countries[tags[k]]
		var o := Vector2i((k % COLS) * CW + 6, (k / COLS) * CH + 3)
		var img := FlagLib.render_image(c["flag"], Util.color_from(c.get("color", "#888")), FW, FH)
		sheet.blend_rect(img, Rect2i(0, 0, FW, FH), o)
		sheet.fill_rect(Rect2i(o.x, o.y + FH + 3, FW, 4), STATUS_COL.get(str(c.get("flag_status", "")), Color.RED))
		index.append("r%d c%d %s | %s | %s | %s" % [k / COLS, k % COLS, tags[k], (c["name"] as Dictionary)["en"], c["flag"].get("ref", "?"), c.get("flag_status", "?")])
	sheet.save_png(base + ".png")
	var f := FileAccess.open(base + ".txt", FileAccess.WRITE)
	f.store_string("\n".join(index) + "\n")
