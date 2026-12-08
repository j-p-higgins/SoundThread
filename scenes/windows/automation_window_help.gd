extends MarginContainer

var param_title_text = ""
var param_help_text = ""

@onready var param_title_label = $ScrollContainer/VBoxContainer/ParmTitle
@onready var param_help_label = $ScrollContainer/VBoxContainer/ParamHelp
@onready var automation_help_label = $ScrollContainer/VBoxContainer/AutomationHelp
@onready var visual_editor_help_label = $ScrollContainer/VBoxContainer/VisualEditorHelp
@onready var text_editor_help_label = $ScrollContainer/VBoxContainer/TextEditorHelp
@onready var file_help_label = $ScrollContainer/VBoxContainer/FileHelp

func setup_help_window() -> void:
	param_title_label.text = param_title_text
	param_help_label.text = param_help_text
	
	automation_help_label.text = "The automation window allows you to create automation data (called brk/break point data by CDP) to vary the value of a parameter over time. There are three main ways to create and edit automation data: visually, text input, and loading existing brk files. Changes you make in one tab will be reflected in the other tabs in the automation window."
	
	visual_editor_help_label.text = "[b]Main Controls[/b]\n[table=2][cell]Double click[/cell][cell]Add or remove automation point[/cell][cell]Middle mouse scroll[/cell][cell]Zoom automation editor[/cell][cell]Click and drag on background[/cell][cell]Select a range of automation points[/cell][cell]Shift Click[/cell][cell]Select multiple automation points[/cell][cell]Click and drag automation point(s)[/cell][cell]Move selected automation points[/cell][cell]Backspace/Delete[/cell][cell]Remove selected automation points[/cell][cell]Alt + Click[/cell][cell]Use secondary automation tool[/cell][/table]\n\n[b]Secondary Tools[/b]\nHolding the alt key changes the mouse to the selected secondary editing tool. Several tools are available and these can be switched between using the buttons along the top left of the automation editor. Where secondary tools draw automation points, the level of detail they draw increases with the zoom level of the automation window. The tools available are:\n\n[table=2][cell]Pencil[/cell][cell]Continuously draw automation points[/cell][cell]Eraser[/cell][cell]Continously remove automation points[/cell][cell]Vertical stretch[/cell][cell]Stretch automation values vertically[/cell][cell]Horizontal stretch[/cell][cell]Stretch automation values horizontally[/cell][cell]Tilt[/cell][cell]Drag mouse horizontally to tilt automation[/cell][cell]Curve[/cell][cell]Drag to draw a curve, clicking the tool button multiple times cycles between s curve, start slow/end fast, and start fast/end slow[/cell][/table]\n\n[b]Automation Generators[/b]\nProvide a way to generate automation shapes that would otherwise be difficult to draw by hand. With nothing selected the automation generated will replace all visible values in the automation editor. If a range of values x values are selected by dragging in the automation editor the generator will fill that range. All generators have a minimum and maximum value control for scaling the range of y values generated. The provided automation editors are:\n\n[table=2][cell]LFOs - Sine, triangle,\nsquare, saw and ramp[/cell][cell]Cycle count sets the number of wave cycles to generate and phase offset sets the starting phase of the generated wave shape[/cell][cell]Random[/cell][cell]Sample and hold noise generator, random count sets the number of random values to generate and smoothness adjusts wether the generated automation steps or slews between values[/cell][cell]Chaos[/cell][cell]Lorenz style chaos generator, unlike random, chaos produces predicatable semi-oscillating outputs[/cell][cell]Drunk walk[/cell][cell]Step count sets the number of values to generate and step size sets how far to move on each value. When generating a value the algorithm flips a coin to decide wether to step upwards in value, or stumble downwards. If the step size would take the value out of the parameter range the remainder of the step wraps back around.[/cell][cell]Function[/cell][cell]Evaluates a function for 'y='. All values are normalised to between 0 and 1 when evaluating the expression, once the expression is evaluated the outputted values are then scaled to the specified range. If values go out of range they are clamped to the maximum and minumum values set. Outputs can be either float or boolean, boolean values are scaled to the maximum and minimum range set for true and false respectively. It can accept standard maths operators, boolean logic, and many built in methods. This uses Godot's expression class, see [url=https://docs.godotengine.org/en/stable/classes/class_expression.html]this documentation for more info[/url][/cell][/table]"
	
	text_editor_help_label.text = "The text editor provides a way to precisely enter and edit all automation values. The + button adds a new automation point between the current automation value and the next one and the x button removes the current automation point. Values entered must be within the range shown at the top of the window."
	
	file_help_label.text = "The file tab allows for saving and loading automation data. Automation data saved from within SoundThread can be loaded into any other automation window and the values will be scaled to the appropriate range for that parameter. The file tab also accepts uploading brk files not made in SoundThread and SoundThread will do its best to interpret the data in that file into a format useable for this parameter."


func _on_visual_editor_help_meta_clicked(meta: Variant) -> void:
	print(meta)
	OS.shell_open(str(meta))
