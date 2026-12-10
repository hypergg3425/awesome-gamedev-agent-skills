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
	var sc := get_global_transform_with_canvas().get_scale()
	var w := clampi(roundi(size.x * maxf(sc.x, 2.0)), 8, 640)   # always at least 2x so downscaling stays crisp
	var h := clampi(roundi(size.y * maxf(sc.y, 2.0)), 8, 640)
	_shown = FlagLib.texture(spec, fallback_color, w, h)
	draw_texture_rect(_shown, Rect2(Vector2.ZERO, size), false)

static func make(flag: Dictionary, color: Color, size_v: Vector2 = Vector2(54, 36)) -> FlagView:
	var f := FlagView.new()
	f.custom_minimum_size = size_v
	f.size = size_v
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return f.setup(flag, color)
