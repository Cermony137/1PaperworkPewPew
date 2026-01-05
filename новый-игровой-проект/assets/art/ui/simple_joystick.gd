extends Control

# Сигналы
signal joystick_moved(vector)
signal joystick_released

# Настройки
@export var max_distance := 75.0
@export var deadzone := 0.15

# Внутренние переменные
var is_dragging := false
var joystick_vector := Vector2.ZERO

func _ready():
	print("🎮 SimpleJoystick готов! Работает с мышью и сенсором")
	custom_minimum_size = Vector2(200, 200)
	center_knob()

func center_knob():
	if $Knob:
		$Knob.position = (size - $Knob.size) / 2

# ОБНОВЛЕННАЯ ФУНКЦИЯ: работает с мышью И сенсором
func _gui_input(event):
	print("🕹️ Джойстик получил событие: ", event.get_class())
	
	# Обрабатываем КАК МЫШЬ (для ПК)
	if event is InputEventMouseButton:
		print("   Кнопка мыши: нажата=", event.pressed, " кнопка=", event.button_index)
		
		if event.button_index == MOUSE_BUTTON_LEFT:  # Левая кнопка мыши
			var local_pos = get_local_mouse_position()
			var area = Rect2(Vector2.ZERO, size)
			
			if area.has_point(local_pos):
				if event.pressed:
					is_dragging = true
					print("   ✓ Мышь в джойстике!")
					update_joystick_position(local_pos)
				else:
					release_joystick()
	
	# Обрабатываем КАК ПЕРЕТАСКИВАНИЕ МЫШИ (для ПК)
	elif event is InputEventMouseMotion and is_dragging:
		print("   Движение мыши")
		update_joystick_position(get_local_mouse_position())
	
	# Обрабатываем КАК СЕНСОР (для мобильных) - оставляем на будущее
	elif event is InputEventScreenTouch:
		print("   Сенсорное касание")
		handle_touch_event(event)
	elif event is InputEventScreenDrag:
		print("   Сенсорное перетаскивание")
		handle_drag_event(event)

func handle_touch_event(event: InputEventScreenTouch):
	var local_pos = get_local_mouse_position()
	var area = Rect2(Vector2.ZERO, size)
	
	if area.has_point(local_pos):
		if event.pressed:
			is_dragging = true
			update_joystick_position(local_pos)
		else:
			release_joystick()

func handle_drag_event(event: InputEventScreenDrag):
	if is_dragging:
		update_joystick_position(get_local_mouse_position())

func update_joystick_position(touch_position: Vector2):
	var center = size / 2
	var direction = touch_position - center
	var distance = direction.length()
	
	# Ограничиваем расстояние
	if distance > max_distance:
		direction = direction.normalized() * max_distance
		distance = max_distance
	
	# Рассчитываем вектор
	if distance < max_distance * deadzone:
		joystick_vector = Vector2.ZERO
	else:
		var normalized_distance = (distance - max_distance * deadzone) / (max_distance * (1 - deadzone))
		joystick_vector = direction.normalized() * clamp(normalized_distance, 0.0, 1.0)
	
	# Двигаем ручку
	if $Knob:
		$Knob.position = center - $Knob.size / 2 + direction
	
	# Отправляем сигнал
	print("   Вектор джойстика: ", joystick_vector)
	joystick_moved.emit(joystick_vector)

func release_joystick():
	is_dragging = false
	joystick_vector = Vector2.ZERO
	
	# Возвращаем ручку
	if $Knob:
		var tween = create_tween()
		tween.tween_property($Knob, "position", 
			(size - $Knob.size) / 2, 
			0.15).set_ease(Tween.EASE_OUT)
	
	joystick_released.emit()
	print("   Джойстик отпущен")

func get_joystick_vector() -> Vector2:
	return joystick_vector

func _draw():
	# Рисуем для наглядности
	draw_circle(size / 2, max_distance, Color(0.5, 0.5, 0.5, 0.2))
	draw_circle(size / 2, max_distance * deadzone, Color(0.3, 0.3, 0.3, 0.3))
