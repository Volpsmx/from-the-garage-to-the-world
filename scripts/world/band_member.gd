extends Node2D

const IDLE_COLUMN := 4
const LOOK_DISTANCE := 60.0

var sprite: Sprite2D
var target: Node2D
var _t := 0.0
var performing := false
var _idle_texture: Texture2D
var _hit := 0.0

func setup(texture: Texture2D, look_target: Node2D) -> void:
	target = look_target
	sprite = Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = Vector2(-16, -38)
	sprite.hframes = 5
	sprite.vframes = 4
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.frame_coords = Vector2i(IDLE_COLUMN, 0)
	add_child(sprite)
	_t = randf() * TAU

func perform(extras: Texture2D) -> void:
	performing = true
	sprite.position = Vector2.ZERO
	if extras:
		_idle_texture = sprite.texture
		sprite.texture = extras
		sprite.vframes = 1
		sprite.frame_coords = Vector2i(1, 0)
	else:
		sprite.frame_coords = Vector2i(IDLE_COLUMN, 0)

func rest() -> void:
	performing = false
	if _idle_texture:
		sprite.texture = _idle_texture
		sprite.vframes = 4
		_idle_texture = null

func hit() -> void:
	_hit = 0.12

func _process(delta: float) -> void:
	if sprite == null:
		return
	if performing:
		_hit = maxf(0.0, _hit - delta)
		sprite.position.y = 1.0 if _hit > 0.0 else 0.0
		return
	_t += delta
	sprite.position.y = -1.0 if sin(_t * 2.2) > 0.35 else 0.0
	var row := 0
	if is_instance_valid(target):
		var d := target.global_position - global_position
		if d.length() < LOOK_DISTANCE:
			if absf(d.x) > absf(d.y) * 1.2:
				row = 2 if d.x > 0.0 else 1
			elif d.y < 0.0:
				row = 3
	sprite.frame_coords = Vector2i(IDLE_COLUMN, row)
