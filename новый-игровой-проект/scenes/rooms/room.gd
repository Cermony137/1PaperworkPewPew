extends TileMap

@export var room_width := 12
@export var room_height := 8

func _ready():
	print("=== СОЗДАЮ ОЧЕНЬ ЯРКУЮ КОМНАТУ ===")
	create_very_visible_room()

func create_very_visible_room():
	clear()
	
	# 1. Создаём ОДИН источник с РАЗНЫМИ ЦВЕТАМИ для разных клеток
	var tile_set = TileSet.new()
	
	# Создаём текстуру с ШАХМАТНОЙ РАСКРАСКОЙ
	var image = Image.create(64 * 3, 64, false, Image.FORMAT_RGBA8)  # 3 тайла в ширину
	
	# Тайл 0: Светло-серый пол
	for x in 64:
		for y in 64:
			image.set_pixel(x, y, Color("cccccc"))
	
	# Тайл 1: Тёмно-серый пол (для шашки)
	for x in 64:
		for y in 64:
			image.set_pixel(x + 64, y, Color("888888"))
	
	# Тайл 2: ЯРКО-КРАСНАЯ СТЕНА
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
	source.create_tile(Vector2i(0, 0))  # Светлый пол
	source.create_tile(Vector2i(1, 0))  # Тёмный пол  
	source.create_tile(Vector2i(2, 0))  # Красная стена
	
	tile_set = tile_set
	
	# 2. ЗАПОЛНЯЕМ ПОЛ ШАХМАТНОЙ ДОСКОЙ
	for x in range(room_width):
		for y in range(room_height):
			var tile_id = 0 if (x + y) % 2 == 0 else 1  # Чередуем цвета
			set_cell(0, Vector2i(x, y), source_id, Vector2i(tile_id, 0))
	
	# 3. КРАСНЫЕ СТЕНЫ - ДЕЛАЕМ ИХ ТОЛСТЫМИ!
	# Верхняя стена (3 тайла в толщину!)
	for layer in range(3):
		var y_pos = -1 - layer
		for x in range(-2, room_width + 2):
			set_cell(0, Vector2i(x, y_pos), source_id, Vector2i(2, 0))
	
	# Нижняя стена
	for layer in range(3):
		var y_pos = room_height + layer
		for x in range(-2, room_width + 2):
			set_cell(0, Vector2i(x, y_pos), source_id, Vector2i(2, 0))
	
	# Левая стена
	for layer in range(3):
		var x_pos = -1 - layer
		for y in range(-2, room_height + 2):
			set_cell(0, Vector2i(x_pos, y), source_id, Vector2i(2, 0))
	
	# Правая стена
	for layer in range(3):
		var x_pos = room_width + layer
		for y in range(-2, room_height + 2):
			set_cell(0, Vector2i(x_pos, y), source_id, Vector2i(2, 0))
	
	print("✅ ЯРКАЯ КОМНАТА СОЗДАНА!")
	print("   Размер: ", room_width * 64, "x", room_height * 64, "px")
	print("   Пол: шахматная доска (светлый/тёмный)")
	print("   Стены: ЯРКО-КРАСНЫЕ, толщина 3 тайла")
	print("   Если не видно стен - нажми 4 или 5 для увеличения обзора!")
