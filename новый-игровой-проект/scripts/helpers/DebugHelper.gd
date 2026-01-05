# DebugHelper.gd
extends Node

static func print_node_tree(node: Node, max_depth: int = 2, current_depth: int = 0) -> void:
	# ФИКС: создаём отступ правильно
	var indent_str = ""
	for i in range(current_depth):
		indent_str += "  "
	
	print(indent_str + "• " + node.name + " (" + node.get_class() + ")")
	
	if current_depth < max_depth:
		for child in node.get_children():
			print_node_tree(child, max_depth, current_depth + 1)

static func print_object_info(obj: Object, obj_name: String = "Объект") -> void:
	print("\n📊 ИНФОРМАЦИЯ О " + obj_name + ":")
	
	# ФИКС: создаём разделитель
	var separator = ""
	for i in range(30):
		separator += "-"
	print(separator)
	
	if obj:
		print("Класс: " + obj.get_class())
		print("Скрипт: " + ("есть" if obj.get_script() else "нет"))
	else:
		print("❌ Объект не существует (null)")
