extends VBoxContainer

@onready var slider = $HSplitContainer/HSlider
@onready var label = $SliderLabel
@onready var value_box = $HSplitContainer/LineEdit
@onready var automation_preview_panel = $HSplitContainer/HSlider/AutomationPreview
@onready var automation_preview_generator = $HSplitContainer/HSlider/AutomationPreview/AutomationPreviewGenerator
@onready var automation_edit_popup = $HSplitContainer/HSlider/PopupMenu

var slider_properties := {}
var undo_redo: UndoRedo
var previous_value
var slider_hovered
signal meta_changed

#Called when the node enters the scene tree for the first time.
func _ready() -> void:
	value_box.text = str(slider.value) # initial value
	
	previous_value = slider.value
	
	var node_title = self.get_parent().title
	
	slider_properties = {
		"node_title" = node_title,
		"parameter_name" = label.text,
		"parameter_help" = self.tooltip_text,
		"minimum_value" = slider.min_value, 
		"maximum_value" = slider.max_value, 
		"step_amount" = slider.step, 
		"default_value" = slider.value, 
		"exponential" = slider.exp_edit,
		"brk_data" = null
	}
	
	automation_preview_generator.exponential = slider_properties.exponential
	automation_preview_generator.min_y = slider_properties.minimum_value
	automation_preview_generator.max_y = slider_properties.maximum_value
	
	if slider.get_meta("brk"): #check if slider can take a break file
		automation_edit_popup.set_item_disabled(0, false)
	else: #if it can't take automation data updata menu to let user know
		automation_edit_popup.set_item_disabled(0, true)
		automation_edit_popup.set_item_text(0, "Automation is not available for this parameter")
		
	AutomationWindowHandler.set_window_scaling(automation_preview_panel)


func _on_h_slider_value_changed(value: float) -> void:
	value_box.text = str(value)

	
func _on_line_edit_text_submitted(new_text: String) -> void:
	_on_line_edit_focus_exited()


func _on_line_edit_focus_exited() -> void:
	#check if input from text box is a valid number for the slider if not choose and appropriate value and set that
	if value_box.text.is_valid_float():
		var new_val = value_box.text.to_float()
		if new_val > slider.max_value:
			slider.value = slider.max_value
		elif new_val < slider.min_value:
			slider.value = slider.min_value
		else:
			slider.set_value_no_signal(new_val)
	else:
		value_box.text = str(slider.value)


#check for right click
func _on_h_slider_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
		slider.value = slider.get_meta("default_value")
		accept_event()

func _on_popup_menu_index_pressed(index: int) -> void:
	match index:
		0: #add/edit automation data
			if slider.has_meta("brk_data"):
				slider_properties.brk_data = slider.get_meta("brk_data", null)
			AutomationWindowHandler.automation_window_requested(self.get_instance_id(), self.get_parent().name, slider_properties, slider.value)
			
		1: #remove automation data
			slider.set_meta("brk_data", null)
			slider_properties.brk_data = null
			slider.editable = true
			automation_edit_popup.set_item_text(0, "Add Automation")
			automation_edit_popup.remove_item(1)

func on_automation_data_received(data):
	slider.set_meta("brk_data", data)
	slider.editable = false
	automation_edit_popup.set_item_text(0, "Edit Automation")
	if automation_edit_popup.get_item_count() <= 1:
		automation_edit_popup.add_item("Remove Automation", 1)
	automation_preview_generator.automation_changed(data)


func _on_h_slider_drag_ended(value_changed: bool) -> void:
	if slider.value != previous_value:
		undo_redo.create_action("Change Slider Value")
		undo_redo.add_do_method(set_slider_value.bind(slider.value))
		undo_redo.add_undo_method(set_slider_value.bind(previous_value))
		undo_redo.commit_action()
		
func set_slider_value(value: float) -> void:
	slider.value = value
	

func _on_h_slider_mouse_entered() -> void:
	if slider.has_meta("brk_data"):
		slider_hovered = true
		await get_tree().create_timer(0.5).timeout
		if slider_hovered:
			var local_pos = DisplayServer.mouse_get_position()  
			automation_preview_panel.position = local_pos
			automation_preview_panel.show()
		


func _on_h_slider_mouse_exited() -> void:
	slider_hovered = false
	automation_preview_panel.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var mouse_pos = get_global_mouse_position()
		if slider.get_global_rect().has_point(mouse_pos):
			automation_preview_panel.hide()
			var local_pos = DisplayServer.mouse_get_position()
			# Show popup at global mouse position
			automation_edit_popup.popup()
			automation_edit_popup.set_position(local_pos)
			accept_event()
