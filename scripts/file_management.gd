extends Node

# unfortunately i need these for other scripts
var mod_folder_name = "Mods"
var resource_folder_name = "Resource Packs"
var maps_folder_name = "Maps"
var worlds_folder_name = "Worlds"
var colors_folder_name = "Color Palettes"
var cc_folder_name = "Custom Content"
var cache_folder_name = "cache"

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
	create_folder(cache_folder_name)
	create_folder(worlds_folder_name)
	
	# then custom content
	create_folder(cc_folder_name)
	dir = DirAccess.open("user://" + cc_folder_name)
	create_folder(mod_folder_name)
	create_folder(resource_folder_name)
	create_folder(maps_folder_name)
	create_folder(colors_folder_name)
	
	print("ok all custom content folders exist now")
