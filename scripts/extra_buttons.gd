extends HBoxContainer

@onready var description_label: Label = $"../SelectedExtra"

func _ready():
	for button in get_children():
		if button is Button:
			button.mouse_entered.connect(_on_button_hovered.bind(button))
			button.mouse_exited.connect(_on_button_unhovered)

func _on_button_hovered(button: Button):
	description_label.text = button.name

func _on_button_unhovered():
	description_label.text = ""
