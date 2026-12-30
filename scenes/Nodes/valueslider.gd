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

func get_parameter_value(current_infile: Array, output_file: String, has_output_duration: bool, output_duration: float, slider_count: int) -> String:
	var slider_values = {
		"value": slider.value,
		"flag": slider.get_meta("flag"),
		"time": slider.get_meta("time"), #checks if slider is a time percentage slider
		"fftwindowcount": slider.get_meta("fftwindowcount"),
		"fftwindowsize": slider.get_meta("fftwindowsize"),
		"outputduration": slider.get_meta("outputduration")
		}
		
	if slider.has_meta("brk_data"):
		var brk_data = slider.get_meta("brk_data")
		if brk_data.size() > 0:
			var brk_file = build_brk_file(current_infile, output_file, brk_data, has_output_duration, output_duration, slider_values.time, slider_count)
			if slider_values.flag.begins_with("-"):
				brk_file = slider_values.flag + brk_file
			return brk_file
		
	
	if slider_values.time == true:
		pass
	elif slider_values.fftwindowcount == true:
		pass
	elif slider_values.fftwindowsize == true:
		pass
	
	var parameter_value = ("%s%.2f" % [slider_values.flag, slider_values.value]) if slider_values.flag.begins_with("-") else str(slider_values.value)
	
	return parameter_value
	
func build_brk_file(current_infile: Array, output_file: String, brk_data: Array, has_output_duration: bool, output_duration: float, time: bool, slider_count: int) -> String:
	#Sort all points by time
	var sorted_brk_data = []
	sorted_brk_data = brk_data.duplicate()
	sorted_brk_data.sort_custom(sort_points)
	
	var calculated_brk = []
	
	#get length of input file in seconds
	var infile_length = 1 #set infile length to dummy value just incase it does get used where it shouldn't to avoid crashes
	if current_infile.size() > 0:
		var soundfile_props = Global.get_soundfile_properties(current_infile[0])
		infile_length = soundfile_props["duration"]
	
	#scale values from automation window to the right length for file and correct slider values
	#if node has an output duration then breakpoint files should be x = outputduration y= slider value else x=input duration, y=value
	if has_output_duration:
		for i in range(sorted_brk_data.size()):
			var point = sorted_brk_data[i]
			var new_x = float(output_duration) * (point.x / 100) #output time
			if i == sorted_brk_data.size() - 1: #check if this is last automation point
				new_x = float(output_duration) + 0.1  # force last point's x to infile_length + 100ms to make sure the file is defo over
			var new_y
			if time: #check if this is a time slider and convert to percentage of input file
				new_y = infile_length * (point.y / 100)
			else:
				new_y = point.y
			calculated_brk.append(Vector2(new_x, new_y))
	else:
		for i in range(sorted_brk_data.size()):
			var point = sorted_brk_data[i]
			var new_x = infile_length * (point.x / 100) #time
			if i == sorted_brk_data.size() - 1: #check if this is last automation point
				new_x = infile_length + 0.1  # force last point's x to infile_length + 100ms to make sure the file is defo over
			calculated_brk.append(Vector2(new_x, point.y))
		
	#make text file
	var brk_file_path = output_file.get_basename() + "_" + str(slider_count) +"_test.txt"
	write_breakfile(calculated_brk, brk_file_path)

	return brk_file_path
func sort_points(a, b):
	return a.x < b.x
	
func write_breakfile(points: Array, path: String):
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		for point in points:
			var line = str(point.x) + " " + str(point.y) + "\n"
			file.store_string(line)
		file.close()
	else:
		print("Failed to open file to write breakfile")
