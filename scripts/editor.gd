extends Node3D

@onready var block_scene: PackedScene = preload("res://prefabs/block.tscn")
@onready var blocks_container: Node3D = $Blocks
@onready var camera: Camera3D = $Cam/Pitch/Camera
@onready var toolbox: Control = $GUI/EditorHUD/Toolbox

const BLOCK_DATA_PATH = "res://data/blocks/"
const MODEL_PATH = "res://models/"

var placement_preview: RigidBody3D
var placement_block_id: String = ""
var placement_valid: bool = false

func _ready() -> void:
	# get all the buttons
	# can't be bothered manually writing out the already long ass hierarchy of nodes that makes the ui work
	var buttons = toolbox.find_children("*", "BaseButton", true, false)
	for button in buttons:
		button.gui_input.connect(_on_toolbox_button_input.bind(button))

# just for updating block previews when placing blocks
func _process(_delta: float) -> void:
	if placement_preview:
		update_block_preview()

func _input(event: InputEvent) -> void:
	# finalise placement when releasing left click
	# left click more like left dick am i right haha
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			if placement_preview:
				place_block()

# create that block motherfucker
func create_block(block_id: String) -> RigidBody3D:
	# load the json file
	var json_path = BLOCK_DATA_PATH + block_id + ".json"
	if not FileAccess.file_exists(json_path):
		push_error("couldn't find " + json_path + " you stupid piece of shit")
		return null
	
	# so glad i made this a function
	var data = Reusables.load_json_file(json_path)
	
	# get the model property from the dictionary
	if not data.has("model"):
		push_error("stupid idiot who made " + block_id + " didn't add a fucking MODEL PROPERTY")
		return null
	
	# why do i use so many variables
	var model_path = MODEL_PATH + data["model"]
	var model = load(model_path)
	
	# hrrrrrrrrrrrrr error compensation because i have to otherwise i rip my hair out
	if model == null:
		push_error("the fucking model  " + model_path + " doesn't exist dipshit")
		return null
	if not model is Mesh:
		push_error("man " + model_path + " ain't even a mesh, idiot")
		return null

	# finally we get to instantiating the block scene and the important shit
	var block = block_scene.instantiate() as RigidBody3D
	block.get_node("Mesh").mesh = model
	return block

# this is for when you click on a toolbox button
func _on_toolbox_button_input(event: InputEvent, button: BaseButton) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			# get the block id from the button name because i conveniently made it so the buttons were named after the files
			var block_id = button.name.trim_suffix("_json")
			begin_block_placement(block_id)

func begin_block_placement(block_id: String) -> void:
	# cancel existing block placement to prevent bs
	cancel_block_placement()

	placement_block_id = block_id

	# create the preview
	placement_preview = create_block(block_id)

	if placement_preview == null:
		return

	blocks_container.add_child(placement_preview)

	# disable physics on the preview
	placement_preview.collision_layer = 0
	placement_preview.collision_mask = 0
	placement_preview.freeze = true

	# initially update the preview
	update_block_preview()


func update_block_preview() -> void:
	var mouse_position = get_viewport().get_mouse_position()

	# create a camera ray
	var ray_origin = camera.project_ray_origin(mouse_position)
	var ray_direction = camera.project_ray_normal(mouse_position)

	var ray_end = ray_origin + ray_direction * 10000.0

	# perform the raycast (ooooh ray tracing woahhhg)
	var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_end
	)

	if placement_preview:
		query.exclude = [placement_preview.get_rid()]

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	if result.is_empty():
		placement_valid = false
		return

	placement_preview.global_position = result.position
	placement_valid = true
	
	# god i rely on variables so much

func place_block() -> void:
	if not placement_preview:
		return

	if not placement_valid:
		cancel_block_placement()
		return

	# restore collisions
	placement_preview.collision_layer = 1
	placement_preview.collision_mask = 1
	placement_preview.freeze = true

	# finish placement
	placement_preview = null
	placement_block_id = ""
	placement_valid = false

# god this is some shitty ass code
func cancel_block_placement() -> void:
	if placement_preview:
		placement_preview.queue_free()

	placement_preview = null
	placement_block_id = ""
	placement_valid = false
