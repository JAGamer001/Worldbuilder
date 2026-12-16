extends Node

var mod_folder_name = "Mods"
var resource_folder_name = "Resource Packs"
var maps_folder_name = "Maps"
var worlds_folder_name = "Worlds"
var colors_folder_name = "Color Palettes"

var dir = DirAccess.open("user://")

func _ready():
	setup_folders()

func create_folder(folder_name):
	if not dir.dir_exists(folder_name):
		print("no " + folder_name + " folder, making one now")
		dir.make_dir(folder_name)

func setup_folders():
	if dir == null:
		push_error("hey where the fuck is the user data directory")
		return
	
	print("hey we found the user data directory")
	
	# first important stuff
	create_folder("cache")
	create_folder("Worlds")
	
	# then custom content
	create_folder("Custom Content")
	dir = DirAccess.open("user://Custom Content")
	create_folder("Mods")
	create_folder("Resource Packs")
	create_folder("Maps")
	create_folder("Color Palettes")
	
	print("ok all custom content folders exist now")
