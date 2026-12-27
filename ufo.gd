extends AnimatedSprite2D

enum State { WANDER, REST, CURIOUS, SLEEP, DRAG }

var state = State.WANDER

var pos = Vector2()
var target = Vector2()
var drag_offset = Vector2()
var mouse_pressed = Vector2()
var velocity = Vector2()
var direction = Vector2(1, 0)

var screen_size = Vector2()
var window_size = Vector2(200, 200)

var timer = 0
var bored = 0
var t = 0;

@onready var area = $Area2D

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	window_size = Vector2(DisplayServer.window_get_size())
	position = window_size / 2
	get_viewport().physics_object_picking = true
	get_viewport().transparent_bg = true
	pos = Vector2(DisplayServer.window_get_position())
	area.input_event.connect(_on_area_input)
	_set_state(state)

func _bounds() -> Rect2:
	var r = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	return Rect2(Vector2(r.position), Vector2(Vector2(r.size - DisplayServer.window_get_size())))

func _set_state(s):
	state = s
	modulate = Color.WHITE
	speed_scale = 1.0
	var b = _bounds()
	match s:
		State.WANDER:
			target = Vector2(randf_range(b.position.x, b.end.x), randf_range(b.position.y, b.end.y))
			play("Hovering")
		State.REST:
			timer = randf_range(2, 5)
			play("Rest")
		State.CURIOUS:
			timer = 4.0
			play("Hovering")
		State.SLEEP:
			target = Vector2(pos.x, b.end.y)
			speed_scale = 0.3
			play("Sleep")
		State.DRAG:
			play("Tilt")


func _physics_process(delta: float) -> void:
	t += delta
	bored += delta
	timer -= delta
	var mouse = Vector2(DisplayServer.mouse_get_position())
	var b = _bounds()
	
	if state == State.DRAG:
		pos = mouse - drag_offset
		DisplayServer.window_set_position(Vector2i(pos))
		return
	
	var goal = pos
	var speed = 0.0
	
	match state:
		State.WANDER:
			goal = target
			speed = 100.0
			if pos.distance_to(target) < 10:
				_set_state(State.REST)
		State.CURIOUS:
			goal = mouse - Vector2(DisplayServer.window_get_size())
			speed = 200
			if timer < 0:
				_set_state(State.WANDER)
		State.REST:
			if timer < 0:
				_set_state(State.CURIOUS if randf() < 0.3 else State.WANDER)
		State.SLEEP:
			goal = target
			speed = 50.0
	
	if bored > 60 and state != State.SLEEP:
		_set_state(State.SLEEP)
	
	goal = goal.clamp(b.position, b.end)
	var wanted = (goal - pos * 2).limit_length(speed)
	velocity = velocity.lerp(wanted, 3 * delta)
	pos += velocity * delta
	DisplayServer.window_set_position(Vector2i(pos.round()))
	

func _on_area_input(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		mouse_pressed = Vector2(DisplayServer.mouse_get_position())
		drag_offset = mouse_pressed - Vector2(DisplayServer.window_get_position())
		bored = 0
		_set_state(State.DRAG)

func _input(event):
	if state == State.DRAG and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		velocity = Vector2.ZERO
		var clicked = Vector2(DisplayServer.mouse_get_position()).distance_to(mouse_pressed) < 5
		_set_state(State.CURIOUS if clicked else State.REST)
