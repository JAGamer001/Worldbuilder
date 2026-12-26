extends TabContainer

var category_scene: PackedScene = preload("res://prefabs/gui/editor_category.tscn")
var section_scene: PackedScene = preload("res://prefabs/gui/editor_section.tscn")
var toolboxEntry_scene: PackedScene = preload("res://prefabs/gui/editor_toolboxEntry.tscn")

var categoryName = "Colors"
var colorsDirectory = "res://data/colors/"

var activeTool = "Measuring Tape"

func _ready() -> void:
	category_setup()
	toolbox_setup()
	color_setup()

func category_setup():
	var categories = Reusables.load_json_file("res://data/categories.json")
	
	for category in categories:
		var node := category_scene.instantiate()
		var icon_file = "res://textures/" + category.get("icon", "")
		
		node.name = str(category.get("name", "nullString"))
		add_child(node)
		set_tab_icon(get_tab_count() - 1, load(icon_file))
		set_tab_title(get_tab_count() - 1, "")
		
		var sections = category.get("sections", [])
		
		for data in sections:
			var section := section_scene.instantiate()
			
			section.name = data
			node.get_node("SectionContainer").add_child(section)
			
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
			
			var section = category.get_node_or_null("SectionContainer/" + section_name)
			
			if section == null:
				push_error("the section " + section_name + " doesn't exist, idiot, im going to the next thing")
				file_name = dir.get_next()
				continue
			
			var grid = section.get_node("GridContainer")
			
			if section == null:
				push_error("the section " + section_name + " doesn't exist, idiot, im going to the next thing")
				file_name = dir.get_next()
				continue
			
			var node = toolboxEntry_scene.instantiate()
			
			node.name = str(file_name)
			grid.add_child(node)
			
			node.text = str(block.get("name", "no name"))
		file_name = dir.get_next()
	print("toolbox is now populated")

func color_setup():
	# get the color category
	var category = get_node_or_null(categoryName)
	if category == null:
		push_error("the category " + categoryName + " couldn't be found >:(") # just in case i type the wrong name
		return
	
	var sectionContainer = category.get_node("SectionContainer")
	
	# the directories to read custom color palettes from
	var directories = [
		colorsDirectory,
		"user://%s/%s/" % [FileManagement.cc_folder_name, FileManagement.colors_folder_name]
	]
	
	# check for cc directory
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(directories[1])): # assuming the second item in the index is the cc folder
		push_error("the directory " + directories[1] + " couldn't be found >:(")
		return
	
	# iterate through directories
	for directory in directories:
		var dir = DirAccess.open(directory)
		
		if dir == null:
			push_error("the directory " + directory + " couldn't be opened i guess")
			continue
		
		var files = dir.get_files()
		
		# iterate through the files... epstein files...
		for file_name in files:
			if not file_name.ends_with(".json"):
				continue
			
			var colors = Reusables.load_json_file(directory + file_name)
			
			if colors == null:
				continue
			
			# create the relevant section
			var section := section_scene.instantiate()
			var grid = section.get_node("GridContainer")
			
			section.name = file_name.get_basename()
			sectionContainer.add_child(section)
			
			var section_label = section.get_node("Label")
			section_label.text = file_name.get_basename()
			
			# populate said section with colors
			for hex in colors:
				var node := toolboxEntry_scene.instantiate()
				
				node.name = str(hex)
				grid.add_child(node)
				
				node.icon = load("res://textures/colorPreview.png")
				node.add_theme_color_override("icon_normal_color", Color(str(hex)))
	print("colors are now populated")
