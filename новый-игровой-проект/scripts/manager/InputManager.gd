# InputManager.gd
extends Node

var joystick = null
var player = null

func setup(joystick_node, player_node) -> void:
	joystick = joystick_node
	player = player_node
	
	print("\n🎮 НАСТРОЙКА УПРАВЛЕНИЯ")
	
	# ФИКС: делаем разделитель без умножения
	var separator = ""
	for i in range(30):
		separator += "-"
	print(separator)
	
	if joystick and player:
		connect_joystick()
	else:
		print("⚠️ Джойстик или игрок не найдены")

func connect_joystick() -> void:
	var signals_to_try = ["joystick_moved", "moved", "input_event"]
	var connected = false
	
	for signal_name in signals_to_try:
		if joystick.has_signal(signal_name):
			if signal_name == "joystick_moved" or signal_name == "moved":
				joystick.connect(signal_name, Callable(self, "_on_joystick_moved"))
				print("✅ Подключён сигнал: " + signal_name)
				connected = true
				break
	
	if not connected:
		print("⚠️ Не удалось подключить джойстик")

func _on_joystick_moved(vector: Vector2) -> void:
	if player and player.has_method("set_move_direction"):
		player.set_move_direction(vector)

func process_keyboard() -> void:
	if not player:
		return
	
	var dir = Vector2.ZERO
	
	if Input.is_action_pressed("move_left"):
		dir.x -= 1
	if Input.is_action_pressed("move_right"):
		dir.x += 1
	if Input.is_action_pressed("move_up"):
		dir.y -= 1
	if Input.is_action_pressed("move_down"):
		dir.y += 1
	
	if dir != Vector2.ZERO:
		dir = dir.normalized()
		if player.has_method("set_move_direction"):
			player.set_move_direction(dir)
		elif "move_input" in player:
			player.move_input = dir
	
	elif (Input.is_action_just_released("move_left") or 
		  Input.is_action_just_released("move_right") or 
		  Input.is_action_just_released("move_up") or 
		  Input.is_action_just_released("move_down")):
		
		if player.has_method("set_move_direction"):
			player.set_move_direction(Vector2.ZERO)
		elif "move_input" in player:
			player.move_input = Vector2.ZERO
	
	if Input.is_action_just_pressed("shoot"):
		print("🔫 ТЕСТ: Выстрел!")
