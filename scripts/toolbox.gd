extends TabContainer

var category_scene: PackedScene = preload("res://prefabs/gui/editor_category.tscn")
var section_scene: PackedScene = preload("res://prefabs/gui/editor_section.tscn")
var toolboxEntry_scene: PackedScene = preload("res://prefabs/gui/editor_toolboxEntry.tscn")

var activeTool = "Measuring Tape"

func _ready() -> void:
	category_setup()
	toolbox_setup()

func category_setup():
	var categories = Reusables.load_json_file("res://data/categories.json")
	
	for category in categories:
		var node := category_scene.instantiate()
		var icon_file = "res://textures/" + category.get("icon", "")
		
		node.name = str(category.get("name", "nullString"))
		add_child(node)
		set_tab_icon(get_tab_count() - 1, load(icon_file))
		
		var sections = category.get("sections", [])
		
		for data in sections:
			var section := section_scene.instantiate()
			
			section.name = data
			node.add_child(section)
			
			var section_label := section.get_node("Label")
			section_label.text = data
	
	print("all categories and sections are now populated")

func toolbox_setup():
	var dir = DirAccess.open("res://data/blocks")
	
	if dir == null:
		push_error("fuck you the blocks directory doesn't exist or something")
		return
	
	dir.list_dir_begin()
	
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var block = Reusables.load_json_file("res://data/blocks/" + file_name)
			
			if block == null:
				file_name = dir.get_next()
				continue
			
			var category_name = str(block.get("category", ""))
			var section_name = str(block.get("section", ""))
			
			var category = get_node_or_null(category_name)
			
			if category == null:
				push_error("the category " + category_name + " doesn't exist, idiot, im going to the next thing")
				file_name = dir.get_next()
				continue
			
			var section = category.get_node_or_null(section_name)
			
			if section == null:
				push_error("the section " + section_name + " doesn't exist, idiot, im going to the next thing")
				file_name = dir.get_next()
				continue
			
			
			var node = toolboxEntry_scene.instantiate()
			
			node.name = str(file_name)
			section.add_child(node)
			
			node.text = str(block.get("name", "no name"))
		file_name = dir.get_next()
	print("toolbox is now populated")
