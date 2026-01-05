extends CharacterBody2D

@export var speed := 200.0
@export var rotation_speed := 8.0

var move_input := Vector2.ZERO

@onready var sprite = $Sprite
@onready var camera = $Camera2D

# Размер ТЕСТОВОЙ комнаты (15x10 тайлов по 64px)
var room_width := 15 * 64  # 960px
var room_height := 10 * 64  # 640px

func _ready():
	print("🎮 Игрок готов для тестовой комнаты")
	setup_camera()
	create_visible_player()

func setup_camera():
	if camera:
		camera.make_current()
		
		# ОЧЕНЬ МАЛЕНЬКИЙ ZOOM чтобы увидеть ВСЮ комнату
		camera.zoom = Vector2(0.08, 0.08)  # Видно в 12.5 раз больше!
		
		# Границы под тестовую комнату
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = room_width
		camera.limit_bottom = room_height
		
		# Отключаем сглаживание границ
		camera.limit_smoothed = false
		
		print("📷 Камера для тестовой комнаты:")
		print("   Zoom: ", camera.zoom)
		print("   Границы: ", camera.limit_right, "x", camera.limit_bottom)
		
		# Проверяем видимость
		check_visibility()
	else:
		print("⚠️ Камеры нет!")

func check_visibility():
	var viewport = get_viewport()
	if viewport:
		var screen = viewport.get_visible_rect().size
		var visible = screen * camera.zoom
		
		print("   Экран: ", screen)
		print("   Видимая область: ", visible)
		print("   Комната: ", room_width, "x", room_height)
		
		if visible.x >= room_width and visible.y >= room_height:
			print("   ✅ Увидим ВСЮ тестовую комнату!")
		else:
			print("   ⚠️ Нужен ещё меньший zoom!")

func create_visible_player():
	# Создаём БОЛЬШОЙ и ЯРКИЙ спрайт
	if not sprite:
		sprite = Sprite2D.new()
		sprite.name = "Sprite"
		add_child(sprite)
	
	# Создаём зелёный круг
	var image = Image.create(96, 96, false, Image.FORMAT_RGBA8)  # Больше!
	for x in 96:
		for y in 96:
			if Vector2(x, y).distance_to(Vector2(48, 48)) < 45:
				image.set_pixel(x, y, Color.GREEN)  # ЗЕЛЁНЫЙ!
			else:
				image.set_pixel(x, y, Color.TRANSPARENT)
	
	var texture = ImageTexture.create_from_image(image)
	sprite.texture = texture
	sprite.centered = true
	
	# Добавляем стрелку направления
	var arrow = Sprite2D.new()
	var arrow_image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for x in 32:
		for y in 32:
			if y < 16 and abs(x - 16) < y:
				arrow_image.set_pixel(x, y, Color.YELLOW)
	
	var arrow_texture = ImageTexture.create_from_image(arrow_image)
	arrow.texture = arrow_texture
	arrow.position = Vector2(0, -20)
	arrow.name = "Arrow"
	sprite.add_child(arrow)
	
	print("🎨 Создан зелёный игрок с жёлтой стрелкой")

func set_move_direction(direction: Vector2) -> void:
	move_input = direction

func _physics_process(delta):
	# Диагональное движение
	var normalized_input = move_input
	if normalized_input.length() > 1:
		normalized_input = normalized_input.normalized()
	
	# Проверка границ
	var new_velocity = normalized_input * speed
	var next_pos = position + new_velocity * delta
	var padding = 48.0  # Больший отступ
	
	# Проверяем все границы
	if next_pos.x < padding:
		new_velocity.x = max(new_velocity.x, 0)
		print("🚫 ЛЕВАЯ стена! X:", int(position.x))
		
	if next_pos.x > room_width - padding:
		new_velocity.x = min(new_velocity.x, 0)
		print("🚫 ПРАВАЯ стена! X:", int(position.x))
		
	if next_pos.y < padding:
		new_velocity.y = max(new_velocity.y, 0)
		print("🚫 ВЕРХНЯЯ стена! Y:", int(position.y))
		
	if next_pos.y > room_height - padding:
		new_velocity.y = min(new_velocity.y, 0)
		print("🚫 НИЖНЯЯ стена! Y:", int(position.y))
	
	velocity = new_velocity
	
	# Вращение
	if sprite and normalized_input.length() > 0.1:
		var target_angle = normalized_input.angle()
		sprite.rotation = lerp_angle(sprite.rotation, target_angle, rotation_speed * delta)
	
	move_and_slide()
	
	# Рисуем отладочную информацию
	queue_redraw()

func _draw():
	# Рисуем границы комнаты
	var room_rect = Rect2(0, 0, room_width, room_height)
	draw_rect(room_rect, Color(1, 0, 0, 0.3), false, 3.0)
	
	# Рисуем центр
	draw_circle(Vector2(room_width/2, room_height/2), 10, Color(0, 1, 0, 0.7))
	
	# Рисуем позицию игрока
	draw_circle(position, 5, Color(0, 0, 1, 0.9))

# Быстрое переключение зума
func change_zoom(new_zoom: float):
	if camera:
		camera.zoom = Vector2(new_zoom, new_zoom)
		print("🔍 Zoom: ", new_zoom)
