extends Node2D
class_name TestRoom

# Размер комнаты
var room_width := 15  # в тайлах
var room_height := 10

func _ready():
	print("=== ТЕСТОВАЯ КОМНАТА С ВИЗУАЛЬНЫМИ СТЕНАМИ ===")
	create_test_room()

func create_test_room():
	# 1. Создаём TileMap для визуализации
	var tilemap = TileMap.new()
	tilemap.name = "TestTileMap"
	tilemap.tile_set = create_test_tileset()
	tilemap.cell_quadrant_size = 16
	add_child(tilemap)
	
	# 2. ЗАПОЛНЯЕМ ВСЁ ЧЁРНЫМ ФОНОМ (стены)
	for x in range(-2, room_width + 2):
		for y in range(-2, room_height + 2):
			tilemap.set_cell(0, Vector2i(x, y), 0, Vector2i(0, 0))  # Чёрный фон
	
	# 3. ВЫРЕЗАЕМ КОМНАТУ (серый пол)
	for x in range(room_width):
		for y in range(room_height):
			tilemap.set_cell(0, Vector2i(x, y), 1, Vector2i(0, 0))  # Серый пол
	
	# 4. ДОБАВЛЯЕМ ВНУТРЕННИЕ СТЕНЫ (коридоры)
	# Вертикальные стены
	for y in range(room_height):
		tilemap.set_cell(0, Vector2i(5, y), 0, Vector2i(0, 0))  # Левая внутренняя стена
		tilemap.set_cell(0, Vector2i(10, y), 0, Vector2i(0, 0)) # Правая внутренняя стена
	
	# Горизонтальные стены
	for x in range(room_width):
		tilemap.set_cell(0, Vector2i(x, 3), 0, Vector2i(0, 0))  # Верхняя внутренняя стена
		tilemap.set_cell(0, Vector2i(x, 7), 0, Vector2i(0, 0))  # Нижняя внутренняя стена
	
	# 5. ПРОХОДЫ В СТЕНАХ (двери)
	# Проход в вертикальной стене
	tilemap.set_cell(0, Vector2i(5, 5), 1, Vector2i(0, 0))
	tilemap.set_cell(0, Vector2i(10, 5), 1, Vector2i(0, 0))
	
	# Проход в горизонтальной стене  
	tilemap.set_cell(0, Vector2i(7, 3), 1, Vector2i(0, 0))
	tilemap.set_cell(0, Vector2i(7, 7), 1, Vector2i(0, 0))
	
	# 6. ПРЕПЯТСТВИЯ (красные)
	var obstacles = [
		Vector2i(2, 2), Vector2i(3, 2),
		Vector2i(12, 8), Vector2i(13, 8),
		Vector2i(8, 2), Vector2i(8, 8)
	]
	
	for obs in obstacles:
		tilemap.set_cell(0, obs, 2, Vector2i(0, 0))
	
	print("✅ Тестовая комната создана!")
	print("   Размер: ", room_width * 64, "x", room_height * 64, "px")
	print("   Цвета:")
	print("   • Чёрный - стены")
	print("   • Серый - пол/проходы")
	print("   • Красный - препятствия")
	print("   • Коридоры между комнатами")

func create_test_tileset():
	var tile_set = TileSet.new()
	
	# Создаём текстуру с 3 тайлами
	var image = Image.create(64 * 3, 64, false, Image.FORMAT_RGBA8)
	
	# Тайл 0: ЧЁРНЫЕ СТЕНЫ
	for x in 64:
		for y in 64:
			image.set_pixel(x, y, Color.BLACK)
	
	# Тайл 1: СЕРЫЙ ПОЛ
	for x in 64:
		for y in 64:
			image.set_pixel(x + 64, y, Color("7f7f7f"))
	
	# Тайл 2: КРАСНЫЕ ПРЕПЯТСТВИЯ
	for x in 64:
		for y in 64:
			image.set_pixel(x + 128, y, Color.RED)
	
	var texture = ImageTexture.create_from_image(image)
	
	# Создаём источник
	var source_id = tile_set.add_source(TileSetAtlasSource.new())
	var source = tile_set.get_source(source_id)
	source.texture = texture
	source.texture_region_size = Vector2i(64, 64)
	
	# Создаём 3 тайла
	source.create_tile(Vector2i(0, 0))  # Стены
	source.create_tile(Vector2i(1, 0))  # Пол
	source.create_tile(Vector2i(2, 0))  # Препятствия
	
	return tile_set

func get_room_info():
	return {
		"width": room_width * 64,
		"height": room_height * 64,
		"tile_width": room_width,
		"tile_height": room_height
	}
