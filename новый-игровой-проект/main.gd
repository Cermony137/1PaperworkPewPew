extends Node

@onready var joystick = $SimpleJoystick
@onready var player = $Gameworld/Player

var current_zoom = 0.08

func _ready():
	print("🎮 ТЕСТОВАЯ КОМНАТА С КОРИДОРАМИ")
	print("================================")
	
	# Удаляем старую комнату если есть
	var old_room = $Gameworld.get_node_or_null("Room")
	if old_room:
		old_room.queue_free()
		print("🗑️ Удалена старая комната")
	
	# Создаём тестовую комнату
	var test_room_scene = load("res://scenes/rooms/TestRoom.tscn")
	if test_room_scene:
		var test_room = test_room_scene.instantiate()
		test_room.name = "TestRoom"
		test_room.position = Vector2.ZERO
		$Gameworld.add_child(test_room)
		print("✅ Создана тестовая комната с коридорами")
	else:
		print("❌ Не могу загрузить TestRoom.tscn")
		print("   Создай сцену TestRoom.tscn с кодом выше")
	
	# Настраиваем игрока
	if player:
		# Ставим в центр комнаты
		player.position = Vector2(480, 320)  # Центр 960x640
		print("📍 Игрок в центре: ", player.position)
		print("   Игрок ЗЕЛЁНЫЙ с жёлтой стрелкой")
	
	# Джойстик
	if joystick and joystick.has_signal("joystick_moved"):
		joystick.joystick_moved.connect(_on_joystick_move)
		print("✅ Джойстик подключен")
	
	print("\n🎯 ЧТО ДОЛЖНО БЫТЬ ВИДНО:")
	print("1. Чёрный фон - внешние стены")
	print("2. Серые квадраты - пол")
	print("3. Красные квадраты - препятствия")
	print("4. Зелёный игрок с жёлтой стрелкой")
	print("5. Коридоры между комнатами")
	print("\n🎮 УПРАВЛЕНИЕ:")
	print("• WASD - движение с диагоналями")
	print("• 1-5 - зум камеры (5 = максимальный обзор)")
	print("• Пробел - информация")

func _on_joystick_move(vector: Vector2):
	if player and player.has_method("set_move_direction"):
		player.set_move_direction(vector)

func _process(delta):
	# Клавиатура с диагоналями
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
		if player and player.has_method("set_move_direction"):
			player.set_move_direction(dir)
	else:
		if player and player.has_method("set_move_direction"):
			player.set_move_direction(Vector2.ZERO)
	
	# Управление зумом
	handle_zoom()
	
	# Информация
	if Input.is_action_just_pressed("shoot"):
		show_debug_info()

func handle_zoom():
	if not player:
		return
	
	if Input.is_key_pressed(KEY_1):
		current_zoom = 0.25
		player.change_zoom(current_zoom)
	elif Input.is_key_pressed(KEY_2):
		current_zoom = 0.15
		player.change_zoom(current_zoom)
	elif Input.is_key_pressed(KEY_3):
		current_zoom = 0.10
		player.change_zoom(current_zoom)
	elif Input.is_key_pressed(KEY_4):
		current_zoom = 0.08
		player.change_zoom(current_zoom)
	elif Input.is_key_pressed(KEY_5):
		current_zoom = 0.05  # Максимальный обзор!
		player.change_zoom(current_zoom)

func show_debug_info():
	print("\n🔍 ДЕБАГ ИНФОРМАЦИЯ:")
	print("   Zoom: ", current_zoom)
	
	if player:
		print("   Позиция игрока: ", player.position)
		
		# Проверяем комнату
		var test_room = $Gameworld.get_node_or_null("TestRoom")
		if test_room and test_room.has_method("get_room_info"):
			var info = test_room.get_room_info()
			print("   Размер комнаты: ", info.width, "x", info.height)
