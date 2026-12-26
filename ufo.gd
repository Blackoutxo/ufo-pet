extends AnimatedSprite2D

var speed = 300
var direction = Vector2(1, 0)

var screen_size = Vector2()
var window_size = Vector2(200, 200)

var idle_timer = 0;
var is_idling = false;

var is_dragging = false;
var drag_offset = Vector2()

@onready var area = $Area2D

func _ready():
	window_size = Vector2(DisplayServer.window_get_size())
	position = window_size / 2
	get_viewport().physics_object_picking = true
	get_viewport().transparent_bg = true
	if area:
		area.input_event.connect(_on_area_input)
	else: 
		push_warning("Area2D child not found; dragging disabled.")

func _physics_process(delta: float) -> void:
	if is_dragging:
		var mouse_pos = Vector2(DisplayServer.mouse_get_position())
		var new_win_pos = mouse_pos - drag_offset
		DisplayServer.window_set_position(Vector2i(new_win_pos))
		return
	
	if is_idling:
		idle_timer -= delta
		if idle_timer < 0: 
			is_idling = false;
			speed = 300;
			play("Hovering")
		return
	
	var screen_rect = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var min_pos = Vector2(screen_rect.position)
	var max_pos = Vector2(screen_rect.end) - window_size

	var window_position = Vector2(DisplayServer.window_get_position())
	var next_pos = window_position + direction * speed * delta
	print(next_pos)
	
	if next_pos.x < min_pos.x:
		next_pos.x = min_pos.x
		direction.x = abs(direction.x)
		flip_h = !flip_h
		_maybe_idle()
	elif next_pos.x > max_pos.x:
		next_pos.x = max_pos.x
		direction.x = -abs(direction.x)
		flip_h = !flip_h
		_maybe_idle()
	
	if next_pos.y < min_pos.y:
		next_pos.y = min_pos.y
		direction.y = abs(direction.y)
		_maybe_idle()
	elif next_pos.y > max_pos.y:
		next_pos.y = max_pos.y
		direction.y = -abs(direction.y)
		_maybe_idle()
	
	DisplayServer.window_set_position(Vector2i(next_pos))

func _on_area_input(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_dragging = true
			var mouse_pos = Vector2(DisplayServer.mouse_get_position())
			var win_pos = Vector2(DisplayServer.window_get_position())
			drag_offset = mouse_pos - win_pos
		else:
			is_dragging = false;

func _maybe_idle():
	if randf() < 0.3:
		is_idling = true;
		idle_timer = randf_range(1.0, 3.0)
		var r = randi() % 3
		if r == 0 :
			play("Tilt")
			speed = 0
