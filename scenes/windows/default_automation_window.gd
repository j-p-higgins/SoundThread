extends Window

signal request_input_files
signal run_process

const minimum_point_spacing = 0.1

var min_x = 0.0 #min max values currently filled with arbitrary values, will be assigned when window is actually made
var max_x = 100.0
var min_y: float
var max_y: float
var exponential: bool
var step_amount: float
var slider_value: float
var automation_values
var param_help = ""

var previous_automation #used for switching tabs

@onready var tab_container = $TabContainer
@onready var automation_editor = $"TabContainer/Visual Editor/PanelContainer/AutomationEditor"
@onready var automation_generator = $"TabContainer/Visual Editor/MarginContainer2/AutomationGenerator"
@onready var text_editor = $"TabContainer/Text Editor"
@onready var file_editor = $TabContainer/File
@onready var help_window = $"TabContainer/?"
@onready var save_dialog = $TabContainer/File/SaveDialog

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$"TabContainer/Visual Editor/Label".text = "Min: " + str(min_y) + ", Max: " + str(max_y) + ", Exponential: " + str(exponential)
	
	automation_editor.min_y = min_y
	automation_editor.max_y = max_y
	automation_editor.exponential = exponential
	automation_editor.minimum_point_spacing = minimum_point_spacing
	
	automation_generator.min_y = min_y
	automation_generator.max_y = max_y
	automation_generator.exponential = exponential
	automation_generator.step_amount = step_amount
	automation_generator.minimum_point_spacing = minimum_point_spacing
	automation_generator.generate_automation_points.connect(_on_generate_automation)
	automation_generator.automation_window = self
	automation_generator.init()
	
	text_editor.min_y = min_y
	text_editor.max_y = max_y
	text_editor.minimum_point_spacing = minimum_point_spacing
	
	file_editor.min_y = min_y
	file_editor.max_y = max_y
	file_editor.exponential = exponential
	file_editor.step_amount = step_amount
	file_editor.minimum_point_spacing = minimum_point_spacing
	file_editor.setup_ui()
	
	file_editor.automation_loaded.connect(_on_automation_file_loaded)
	
	#intialise automation start and end
	if automation_values == null:
		automation_editor.automation_points = [Vector2(0.0, slider_value), Vector2(100, slider_value)]
		text_editor.automation_points = [Vector2(0.0, slider_value), Vector2(100, slider_value)]
	else:
		automation_editor.automation_points = automation_values
		text_editor.automation_points = automation_values
		
	help_window.param_title_text = self.title
	help_window.param_help_text = param_help
	help_window.setup_help_window()


func _on_close_requested() -> void:

	var data
	#check which tab was edited last and pass that data to the slider
	match tab_container.current_tab:
		0:
			data = automation_editor.automation_points
		1:
			data = text_editor.automation_points
		2:
			data = file_editor.automation_points
		_:
			data = previous_automation
	if data != [Vector2(0.0, slider_value), Vector2(100, slider_value)]:
		#if it does equal this no automation was added only the default state was loaded up and then closed again so dont save
		var instance_id = self.get_meta("slider_id")
		var slider = instance_from_id(instance_id)
		slider.on_automation_data_received(data)
		
	self.hide()
	self.queue_free()


func _on_tab_container_tab_changed(tab: int) -> void:
	var last_tab_number = tab_container.get_previous_tab()
	match last_tab_number:
		0:
			previous_automation = automation_editor.automation_points.duplicate()
		1:
			previous_automation = text_editor.automation_points.duplicate()
		2:
			previous_automation = file_editor.automation_points.duplicate()
			
	match tab:
		0:
			automation_editor.selected_points = []
			automation_editor.automation_points = previous_automation
			automation_editor.automation_points = format_array_for_visual_editor(automation_editor.automation_points)
			automation_editor.select_points_in_drag_range()
		1:
			text_editor.automation_points = previous_automation
			text_editor.create_gui()
		2:
			file_editor.automation_points = previous_automation
				
func format_array_for_visual_editor(array_to_format: Array) -> Array:
	var last_point = array_to_format[array_to_format.size() - 1]
	array_to_format.insert(1, last_point)
	array_to_format.remove_at(array_to_format.size() - 1)
	return array_to_format
	
func _on_automation_file_loaded(loaded_automation_points: Array, change_tab:= true) -> void:
	text_editor.automation_points = loaded_automation_points
	loaded_automation_points = format_array_for_visual_editor(loaded_automation_points)
	automation_editor.selected_points = []
	automation_editor.automation_points = loaded_automation_points
	if change_tab:
		tab_container.current_tab = 0

func _on_generate_automation() -> void:
	var selection_start = automation_editor.selection_start
	var selection_end = automation_editor.selection_end
	var reset_selection = false
	if selection_start == null or selection_end == null:
		#nothing selected set the range for generation to be the visable screen region
		selection_start = automation_editor.zoomed_offset
		selection_end = (100 / automation_editor.zoom_factor) + automation_editor.zoomed_offset
		reset_selection = true
	selection_start = clamp(selection_start, 0, 100)
	selection_end = clamp(selection_end, 0, 100)
	automation_editor.selection_start = selection_start
	automation_editor.selection_end = selection_end
	
	var new_automation_points = automation_generator.generate_automation(selection_start, selection_end, 1 / automation_editor.zoom_factor)
	if new_automation_points.size() < 2:
		#generation failed, keep any old values
		return
		
	load_generated_automation(new_automation_points, reset_selection)
	
func load_generated_automation(new_automation_points: Array, reset_selection: bool) -> void:
	automation_editor.select_points_in_drag_range()
	automation_editor.delete_selected_points(false, true)

	
	automation_editor.automation_points.append_array(new_automation_points)
	
	if automation_editor.automation_points[automation_editor.automation_points.size() - 1].x == 100:
		var formatted_array = format_array_for_visual_editor(automation_editor.automation_points)
		automation_editor.automation_points = formatted_array
	automation_editor.select_points_in_drag_range()
	
	if reset_selection:
		automation_editor.selection_start = null
		automation_editor.selection_end = null
	
	automation_editor.clean_up_duplicate_values()
	
	#grab the focus back to the automation editor so added automation can be deleted if wanted
	automation_editor.grab_focus()
	
	automation_editor.queue_redraw()
	
func process_complete(command: String, args: Array) -> void:
	var generated_envelope_file = automation_generator.generated_envelope_file
	if FileAccess.file_exists(generated_envelope_file):
		var formatted_automation = file_editor.parse_file(generated_envelope_file, true, automation_generator.range_min, automation_generator.range_max, true, automation_editor.selection_start, automation_editor.selection_end)
		
		load_generated_automation(formatted_automation, false)
		
		#delete envelope file now processed
		var is_windows = OS.get_name() == "Windows"
		var delete_cmd = "del" if is_windows else "rm"
		print(delete_cmd)
		
		run_process.emit(delete_cmd, [generated_envelope_file], self, false)
		
		
	
	
