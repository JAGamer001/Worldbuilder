extends Node

# unfortunately i need these for other scripts
var mod_folder_name := "Mods"
var resource_folder_name := "Resource Packs"
var maps_folder_name := "Maps"
var worlds_folder_name := "Worlds"
var colors_folder_name := "Color Palettes"
var cc_folder_name := "Custom Content"
var cache_folder_name := "cache"
var model_folder_name := "Models"

func _ready():
	setup_folders()

func setup_folders():
	var dir = DirAccess.open("user://")
	
	if dir == null:
		push_error("hey where the fuck is the user data directory")
		return
	
	print("hey we found the user data directory")
	
	# first important stuff
	Reusables.create_folder(dir, worlds_folder_name)
	Reusables.create_folder(dir, model_folder_name)
	
	# then custom content
	Reusables.create_folder(dir, cc_folder_name)
	dir = DirAccess.open("user://" + cc_folder_name)
	Reusables.create_folder(dir, mod_folder_name)
	Reusables.create_folder(dir, resource_folder_name)
	Reusables.create_folder(dir, maps_folder_name)
	Reusables.create_folder(dir, colors_folder_name)
	
	# now the cache
	dir = DirAccess.open("user://")
	Reusables.create_folder(dir, cache_folder_name)
	dir = DirAccess.open("user://" + cache_folder_name)
	Reusables.create_folder(dir, "icons")
	
	print("ok all custom content folders exist now")
