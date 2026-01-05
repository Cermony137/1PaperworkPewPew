extends Node2D

# === ВСЕ ПЕРЕМЕННЫЕ ЗДЕСЬ ===
var current_room = null  # ОБЪЯВЛЯЕМ ПЕРЕМЕННУЮ!

func _ready():
	print("🛠️ RoomManager готов")
	
	# Ищем комнату
	find_room()
	
	if current_room:
		print("✅ Нашёл комнату: ", current_room.name)
	else:
		print("⚠️ Комната не найдена")

# Простой поиск комнаты
func find_room():
	print("🔍 Ищу комнату...")
	
	# Ищем среди дочерних узлов
	for child in get_children():
		print("  Проверяю: ", child.name)
		
		# Если это TileMap - это наша комната
		if child is TileMap:
			current_room = child
			print("  ✅ Это TileMap!")
			break

# Получить позицию спавна
func get_player_spawn_position():
	print("📍 Запрашиваю позицию спавна...")
	
	if current_room:
		# Пробуем получить размер из комнаты
		var room_width = 12
		var room_height = 8
		
		# Проверяем есть ли свойства
		if current_room.has_method("get_used_rect"):
			var rect = current_room.get_used_rect()
			room_width = rect.size.x
			room_height = rect.size.y
			print("  Размер из get_used_rect: ", room_width, "x", room_height)
		
		# Центр комнаты
		var spawn_x = room_width * 32  # 64/2
		var spawn_y = room_height * 32
		
		# Ограничиваем
		spawn_x = clamp(spawn_x, 100, room_width * 64 - 100)
		spawn_y = clamp(spawn_y, 100, room_height * 64 - 100)
		
		print("  Спавн: (", spawn_x, ", ", spawn_y, ")")
		return Vector2(spawn_x, spawn_y)
	
	# Если комнаты нет - позиция по умолчанию
	print("  Использую позицию по умолчанию")
	return Vector2(300, 200)

# Информация о комнате
func print_room_info():
	print("📊 Информация о комнате:")
	
	if current_room:
		print("  Имя: ", current_room.name)
		print("  Тип: ", current_room.get_class())
	else:
		print("  ❌ Комната не найдена")

# Настроить камеру
func setup_camera_limits(camera):
	print("📷 Настройка камеры...")
	
	if not camera:
		print("  ❌ Камера не передана")
		return
	
	if current_room:
		# Размер комнаты
		var room_width = 12
		var room_height = 8
		
		if current_room.has_method("get_used_rect"):
			var rect = current_room.get_used_rect()
			room_width = rect.size.x
			room_height = rect.size.y
		
		# Лимиты в пикселях
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = room_width * 64
		camera.limit_bottom = room_height * 64
		
		print("  Лимиты: ", camera.limit_right, "x", camera.limit_bottom)
	else:
		print("  ⚠️ Комнаты нет, лимиты не установлены")
