extends Node

func load_json_file(file):
	var dir := FileAccess.open(file, FileAccess.READ)
	
	if dir == null:
		push_error("idfk the json file " + file + " is null")
		return null
	
	var json := JSON.new()
	var error := json.parse(dir.get_as_text())
	
	if error != OK:
		push_error("sum bs json error for the file " + file + " at %d: %s" % [
			json.get_error_line(),
			json.get_error_message()
		])
		return
	
	return json.data

func create_folder(dir, folder_name):
	if not dir.dir_exists(folder_name):
		print("no " + folder_name + " folder, making one now")
		dir.make_dir(folder_name)

func load_folder(folder_dir: String, deep: bool):
	pass
