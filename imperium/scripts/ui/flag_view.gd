class_name FlagView
extends Control
## Displays a country's flag from the FlagLib texture cache, rendered at the control's physical pixel size.

var spec: Dictionary = {}
var fallback_color := Color.GRAY
var _shown: Texture2D   ## keeps the drawn texture alive for as long as this view's canvas item references it (FlagLib evicts its cache)

func setup(flag: Dictionary, color: Color) -> FlagView:
	spec = flag
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fallback_color = color
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(54, 36)
	queue_redraw()
	return self

func _ready() -> void:
	resized.connect(queue_redraw)

func _draw() -> void:
	if size.x < 2.0 or size.y < 2.0:
		return
	var r := fit_rect()
	var sc := get_global_transform_with_canvas().get_scale()
	var w := clampi(roundi(r.size.x * maxf(sc.x, 2.0)), 8, 640)   # always at least 2x so downscaling stays crisp
	var h := clampi(roundi(r.size.y * maxf(sc.y, 2.0)), 8, 640)
	_shown = FlagLib.texture(spec, fallback_color, w, h)
	draw_texture_rect(_shown, r, false)

func shown_texture() -> Texture2D:
	return _shown

## The flag's own aspect ratio (data/flags.json `ar`).
func flag_aspect() -> float:
	return clampf(float(FlagLib.resolve(spec, fallback_color).get("ar", 1.5)), 0.5, 3.0)

## Largest rectangle of the flag's aspect ratio centred in the control: a container that stretches the view never distorts the flag.
func fit_rect() -> Rect2:
	var ar := flag_aspect()
	var fw := size.x
	var fh := fw / ar
	if fh > size.y:
		fh = size.y
		fw = fh * ar
	return Rect2((size.x - fw) * 0.5, (size.y - fh) * 0.5, fw, fh)

static func make(flag: Dictionary, color: Color, size_v: Vector2 = Vector2(54, 36)) -> FlagView:
	var f := FlagView.new()
	f.custom_minimum_size = size_v
	f.size = size_v
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # never stretched by an HBox/VBox: a tall wrapped label next to it must not distort the flag
	f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return f.setup(flag, color)
