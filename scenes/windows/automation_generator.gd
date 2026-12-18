extends VBoxContainer

signal generate_automation_points

var automation_window

var min_y: float
var max_y: float
var exponential: bool
var step_amount: float
var minimum_point_spacing = 0.1

var selected_generator
var cycle_count = 2
var starting_phase = 0
var range_min
var range_max
var pulse_width = 50.0
var chaos_speed = 10
var random_smoothness = 0
var drunk_step_size = 5.0
var loaded_sound_files = []
var selected_sound_file 
var generated_envelope_file


@onready var ui_container = $GeneratorCustomUI
@onready var generate_button = $GenerateAutomation
@onready var function_container = $FunctionContainer
@onready var function_editor = $FunctionContainer/FunctionEditor
@onready var function_error_label = $FunctionErrorLabel
@onready var envelope_container = $LoadSoundFileContainer
@onready var sound_file_selector = $LoadSoundFileContainer/SoundFileSelector
@onready var load_sound_file_dialog = $LoadSoundFile

var value_slider = preload("res://scenes/Nodes/simpleslider.tscn")
var rng = RandomNumberGenerator.new()

func init() -> void:
	_on_generator_type_item_selected(0)
	range_min = min_y
	range_max = max_y

func _on_generator_type_item_selected(index: int) -> void:
			
			
	if index != 8:
		envelope_container.hide()
	if index != 9:
		function_container.hide()
		function_error_label.hide()
	
		
	match index:
		0, 1, 2, 3, 4: #sine triangle square saw ramp
			if selected_generator not in [0, 1, 2, 3, 4]:
				for child in ui_container.get_children():
					child.queue_free()
					
				var cycles_label = Label.new()
				var cycles_slider = value_slider.instantiate()
				var phase_label = Label.new()
				var phase_slider = value_slider.instantiate()
				var min_label = Label.new()
				var min_slider = value_slider.instantiate()
				var max_label = Label.new()
				var max_slider = value_slider.instantiate()
				var pw_label = Label.new()
				var pw_slider = value_slider.instantiate()
				
				cycles_label.text = "Cycle Count:"
				phase_label.text = "Starting Phase:"
				min_label.text = "Minimum Value:"
				max_label.text = "Maximum Value:"
				pw_label.text = "Pulse Width:"
				
				cycles_slider.min_value = 0.1
				cycles_slider.max_value = 20
				cycles_slider.exponential = false
				cycles_slider.step_amount = 0.1
				cycles_slider.init_value = 2
				cycles_slider.value_changed.connect(_on_cycle_count_changed)
				
				phase_slider.min_value = 0
				phase_slider.max_value = 359
				phase_slider.exponential = false
				phase_slider.step_amount = 1.0
				phase_slider.init_value = 0
				phase_slider.value_changed.connect(_on_starting_phase_changed)
				
				min_slider.min_value = min_y
				min_slider.max_value = max_y
				min_slider.exponential = exponential
				min_slider.step_amount = step_amount
				min_slider.init_value = min_y
				min_slider.value_changed.connect(_on_range_min_changed)
				
				max_slider.min_value = min_y
				max_slider.max_value = max_y
				max_slider.exponential = exponential
				max_slider.step_amount = step_amount
				max_slider.init_value = max_y
				max_slider.value_changed.connect(_on_range_max_changed)
				
				pw_slider.min_value = 5
				pw_slider.max_value = 95
				pw_slider.exponential = false
				pw_slider.step_amount = 0.1
				pw_slider.init_value = 50
				pw_slider.value_changed.connect(_on_pw_changed)
				
				for ui_element in [cycles_label, cycles_slider, phase_label, phase_slider, min_label, min_slider, max_label, max_slider, pw_label, pw_slider]:
					if index != 2:
						pw_label.hide()
						pw_slider.hide()
					ui_container.add_child(ui_element)
					
			elif index in [0, 1, 3, 4]:
				#a horrible fix to hide the pulse width slider if not needed
				var i = 0
				for child in ui_container.get_children():
					if i > 7:
						child.hide()
					i += 1
			else:
				for child in ui_container.get_children():
					child.show()
		5: #random
			if selected_generator != 5:
				for child in ui_container.get_children():
					child.queue_free()
					
				var min_label = Label.new()
				var min_slider = value_slider.instantiate()
				var max_label = Label.new()
				var max_slider = value_slider.instantiate()
				var amount_label = Label.new()
				var amount_slider = value_slider.instantiate()
				var smoothness_label = Label.new()
				var smoothness_slider = value_slider.instantiate()
				
				min_label.text = "Minimum Value:"
				max_label.text = "Maximum Value:"
				amount_label.text = "Random Count:"
				smoothness_label.text = "Smoothness:"
				
				min_slider.min_value = min_y
				min_slider.max_value = max_y
				min_slider.exponential = exponential
				min_slider.step_amount = step_amount
				min_slider.init_value = min_y
				min_slider.value_changed.connect(_on_range_min_changed)
				
				max_slider.min_value = min_y
				max_slider.max_value = max_y
				max_slider.exponential = exponential
				max_slider.step_amount = step_amount
				max_slider.init_value = max_y
				max_slider.value_changed.connect(_on_range_max_changed)
				
				amount_slider.min_value = 2
				amount_slider.max_value = 100
				amount_slider.exponential = true
				amount_slider.step_amount = 1.0
				amount_slider.init_value = 10.0
				amount_slider.value_changed.connect(_on_cycle_count_changed)
				
				smoothness_slider.min_value = 0
				smoothness_slider.max_value = 1
				smoothness_slider.exponential = false
				smoothness_slider.step_amount = 0.01
				smoothness_slider.init_value = 0
				smoothness_slider.value_changed.connect(_on_random_smoothness_changed)
				
				for ui_element in [min_label, min_slider, max_label, max_slider, amount_label, amount_slider, smoothness_label, smoothness_slider]:
					ui_container.add_child(ui_element)
		6: #chaos
			if selected_generator != 6:
				for child in ui_container.get_children():
					child.queue_free()
				var min_label = Label.new()
				var min_slider = value_slider.instantiate()
				var max_label = Label.new()
				var max_slider = value_slider.instantiate()
				var rate_label = Label.new()
				var rate_slider = value_slider.instantiate()
				
				min_label.text = "Minimum Value:"
				max_label.text = "Maximum Value:"
				rate_label.text = "Chaos Rate:"
				
				min_slider.min_value = min_y
				min_slider.max_value = max_y
				min_slider.exponential = exponential
				min_slider.step_amount = step_amount
				min_slider.init_value = min_y
				min_slider.value_changed.connect(_on_range_min_changed)
				
				max_slider.min_value = min_y
				max_slider.max_value = max_y
				max_slider.exponential = exponential
				max_slider.step_amount = step_amount
				max_slider.init_value = max_y
				max_slider.value_changed.connect(_on_range_max_changed)
				
				rate_slider.min_value = 1
				rate_slider.max_value = 100
				rate_slider.exponential = true
				rate_slider.step_amount = 1.0
				rate_slider.init_value = 10.0
				rate_slider.value_changed.connect(_on_chaos_speed_changed)
				
				for ui_element in [min_label, min_slider, max_label, max_slider, rate_label, rate_slider]:
					ui_container.add_child(ui_element)
					
		7: #drunk walk
			if selected_generator != 7:
				for child in ui_container.get_children():
					child.queue_free()
					
				var min_label = Label.new()
				var min_slider = value_slider.instantiate()
				var max_label = Label.new()
				var max_slider = value_slider.instantiate()
				var step_count_label = Label.new()
				var step_count_slider = value_slider.instantiate()
				var step_size_label = Label.new()
				var step_size_slider = value_slider.instantiate()
				
				min_label.text = "Minimum Value:"
				max_label.text = "Maximum Value:"
				step_count_label.text = "Step Count:"
				step_size_label.text = "Step Size (%):"
				
				min_slider.min_value = min_y
				min_slider.max_value = max_y
				min_slider.exponential = exponential
				min_slider.step_amount = step_amount
				min_slider.init_value = min_y
				min_slider.value_changed.connect(_on_range_min_changed)
				
				max_slider.min_value = min_y
				max_slider.max_value = max_y
				max_slider.exponential = exponential
				max_slider.step_amount = step_amount
				max_slider.init_value = max_y
				max_slider.value_changed.connect(_on_range_max_changed)
				
				step_count_slider.min_value = 2
				step_count_slider.max_value = 100
				step_count_slider.exponential = true
				step_count_slider.step_amount = 1.0
				step_count_slider.init_value = 10.0
				step_count_slider.value_changed.connect(_on_cycle_count_changed)
				
				step_size_slider.min_value = 1
				step_size_slider.max_value = 99
				step_size_slider.exponential = true
				step_size_slider.step_amount = 0.01
				step_size_slider.init_value = 5.0
				step_size_slider.value_changed.connect(_on_step_size_changed)
				
				for ui_element in [min_label, min_slider, max_label, max_slider, step_count_label, step_count_slider, step_size_label, step_size_slider]:
					ui_container.add_child(ui_element)
		8: #extract envelope
			if selected_generator != 8:
				for child in ui_container.get_children():
					child.queue_free()
			var min_label = Label.new()
			var min_slider = value_slider.instantiate()
			var max_label = Label.new()
			var max_slider = value_slider.instantiate()
			
			min_label.text = "Minimum Value:"
			max_label.text = "Maximum Value:"

			
			min_slider.min_value = min_y
			min_slider.max_value = max_y
			min_slider.exponential = exponential
			min_slider.step_amount = step_amount
			min_slider.init_value = min_y
			min_slider.value_changed.connect(_on_range_min_changed)
			
			max_slider.min_value = min_y
			max_slider.max_value = max_y
			max_slider.exponential = exponential
			max_slider.step_amount = step_amount
			max_slider.init_value = max_y
			max_slider.value_changed.connect(_on_range_max_changed)
			
			
			for ui_element in [min_label, min_slider, max_label, max_slider]:
				ui_container.add_child(ui_element)
					
			envelope_container.show()
			automation_window.request_input_files.emit(self)
			
		9: #function
			if selected_generator != 9:
				for child in ui_container.get_children():
					child.queue_free()
					
			var min_label = Label.new()
			var min_slider = value_slider.instantiate()
			var max_label = Label.new()
			var max_slider = value_slider.instantiate()
			
			min_label.text = "Minimum Value:"
			max_label.text = "Maximum Value:"
			
			min_slider.min_value = min_y
			min_slider.max_value = max_y
			min_slider.exponential = exponential
			min_slider.step_amount = step_amount
			min_slider.init_value = min_y
			min_slider.value_changed.connect(_on_range_min_changed)
			
			max_slider.min_value = min_y
			max_slider.max_value = max_y
			max_slider.exponential = exponential
			max_slider.step_amount = step_amount
			max_slider.init_value = max_y
			max_slider.value_changed.connect(_on_range_max_changed)
			
			
			for ui_element in [min_label, min_slider, max_label, max_slider]:
				ui_container.add_child(ui_element)
			
			function_container.show()
	selected_generator = index

func _on_cycle_count_changed(value: float) -> void:
	cycle_count = value

	
func _on_starting_phase_changed(value: float) -> void:
	starting_phase = value

func _on_range_min_changed(value: float) -> void:
	range_min = value
	
func _on_range_max_changed(value: float) -> void:
	range_max = value

func _on_pw_changed(value: float) -> void:
	pulse_width = value
	
func _on_chaos_speed_changed(value: float) -> void:
	chaos_speed = value

func _on_random_smoothness_changed(value: float) -> void:
	random_smoothness = value

func _on_step_size_changed(value: float) -> void:
	drunk_step_size = value

func _on_generate_automation_pressed() -> void:
	generate_automation_points.emit()

func generate_automation(selection_start: float, selection_end: float, point_spacing: float) -> Array:
	var new_automation_points = []
	
	var current_automation_points = [] #delete
	
	match selected_generator:
		0: #sine
			var number_of_points_to_generate = ((selection_end - selection_start) / point_spacing) + 1
			for i in range(number_of_points_to_generate):
				var step = (i / number_of_points_to_generate) * (2 * PI)
				var generated_y = generate_sine(step)
				var new_x = selection_start + (point_spacing * i)
				new_automation_points.append(Vector2(new_x, generated_y))
				
		1: #triangle
			var number_of_points_to_generate = (cycle_count * 4)
			var step = (selection_end - selection_start) / number_of_points_to_generate
			var normalised_phase_offset = starting_phase / 360
			
			new_automation_points.append(Vector2(selection_start, generate_triangle(0)))
			
			var current_step = selection_start - (((selection_end - selection_start) / cycle_count) * normalised_phase_offset)
			
			while current_step <= selection_end:
				if current_step > selection_start:
					var normalised_x = (current_step - selection_start) / (selection_end - selection_start)
					var generated_y = generate_triangle(normalised_x)
					new_automation_points.append(Vector2(current_step, generated_y))
				
				current_step += step
				
			if (current_step - step) < selection_end:
				new_automation_points.append(Vector2(selection_end, generate_triangle(1)))


		2: #square
			var step = (selection_end - selection_start) / cycle_count
			var normalised_phase_offset = starting_phase / 360
			var normalised_pulse_width = pulse_width / 100
			
			var current_step = selection_start - (step * normalised_phase_offset)
			
			if current_step <= selection_start:
				var generated_y
				if normalised_phase_offset <= normalised_pulse_width:
					generated_y = 1
				else:
					generated_y = 0
				new_automation_points.append(Vector2(selection_start, normalised_generation_to_value(generated_y)))
			
			while current_step <= selection_end:
				var generated_x = current_step
				if generated_x > selection_start and generated_x <= selection_end:
					new_automation_points.append(Vector2(generated_x, normalised_generation_to_value(1)))
				generated_x = current_step + (step * normalised_pulse_width)
				if generated_x > selection_start and generated_x <= selection_end:
					new_automation_points.append(Vector2(generated_x, normalised_generation_to_value(1)))
				generated_x = current_step + (step * normalised_pulse_width) + minimum_point_spacing
				if generated_x > selection_start and generated_x <= selection_end:
					new_automation_points.append(Vector2(generated_x, normalised_generation_to_value(0)))
				generated_x = current_step + step - minimum_point_spacing
				if generated_x > selection_start and generated_x <= selection_end:
					new_automation_points.append(Vector2(generated_x, normalised_generation_to_value(0)))
				current_step += step
				
			if (current_step - step) < selection_end:
				var last_value = new_automation_points[new_automation_points.size() - 1].y
				new_automation_points.append(Vector2(100.0, last_value))
			
				
		3, 4: #saw and ramp
			var step = (selection_end - selection_start) / cycle_count
			var normalised_phase_offset = starting_phase / 360
			
			var starting_value = normalised_phase_offset
			if selected_generator == 3:
				starting_value = (starting_value * -1) + 1
			new_automation_points.append(Vector2(selection_start, normalised_generation_to_value(starting_value)))
			
			var current_step = selection_start - (step * normalised_phase_offset)
			
			var phase_0 = 1
			var phase_360 = 0
			if selected_generator == 4:
				phase_0 = 0
				phase_360 = 1
			
			
			while current_step <= selection_end:
				var generated_y
				var generated_x
				if current_step > selection_start:
					generated_y = normalised_generation_to_value(phase_0)
					generated_x = current_step
					new_automation_points.append(Vector2(generated_x, generated_y))
					if current_step + step <= selection_end:
						generated_y = normalised_generation_to_value(phase_360)
						generated_x = current_step + step - point_spacing
						new_automation_points.append(Vector2(generated_x, generated_y))
				else:
					if current_step + step <= selection_end:
						generated_y = normalised_generation_to_value(phase_360)
						generated_x = current_step + step - point_spacing
						new_automation_points.append(Vector2(generated_x, generated_y))
					
				current_step += step
					
			if (current_step - step) < selection_end:
				var final_point_normalised_phase = fmod((current_step - selection_end) / step, 1)
				if selected_generator == 4:
					final_point_normalised_phase = (final_point_normalised_phase * -1) + 1
				var generated_y = normalised_generation_to_value(final_point_normalised_phase)
				new_automation_points.append(Vector2(selection_end, generated_y))
		5: #noise
			var step = (selection_end - selection_start) / cycle_count
			var smoothing_offset = (step * abs(random_smoothness * -1))
			var current_step = selection_start
			for i in range(cycle_count):
				var generated_y = generate_noise()
				var generated_x = current_step
				if random_smoothness < 1:
					new_automation_points.append(Vector2(generated_x, generated_y))
					if i == (cycle_count - 1):
						generated_x = selection_end
					else:
						generated_x += abs(step - smoothing_offset - minimum_point_spacing)
					new_automation_points.append(Vector2(generated_x, generated_y))
				else:
					if i == (cycle_count - 1):
						new_automation_points.append(Vector2(selection_end, generated_y))
					else:
						new_automation_points.append(Vector2(generated_x, generated_y))
				current_step += step + (smoothing_offset / (cycle_count -1))
		6: #chaos
			var x = rng.randf_range(-10, 10)
			var y = rng.randf_range(-15, 15)
			var z = rng.randf_range(10, 40)

			var number_of_points_to_generate = ((selection_end - selection_start) / point_spacing) + 1
			
			for i in range(number_of_points_to_generate):
				var generated_chaos = generate_chaos(x, y, z)
				x = generated_chaos[0]
				y = generated_chaos[1]
				z = generated_chaos[2]
				#scale x value, it should range between -20 and 20
				var normalised_y = remap(clamp(x, -20, 20), -20, 20, 0, 1)
				var generated_y = normalised_generation_to_value(normalised_y)
				var generated_x = selection_start + (point_spacing * i)
				new_automation_points.append(Vector2(generated_x, generated_y))
				
		7: #drunk walk
			var step = (selection_end - selection_start) / cycle_count
			var normalised_drunk_step = drunk_step_size / 100
			
			var generated_values = [generate_noise(true)]
			
			for i in range(cycle_count - 1):
				var generated_value = generate_drunk_walk(generated_values[i], normalised_drunk_step)
				if i == cycle_count - 2:
					#final value denormalise it
					generated_value = normalised_generation_to_value(generated_value)
					
				generated_values.append(generated_value)
				
				#convert previous steps normalised value to actual value
				generated_values[i] = normalised_generation_to_value(generated_values[i])
			
			var current_step = selection_start
			for value in generated_values:
				new_automation_points.append(Vector2(current_step, value))
				current_step += step
				if current_step < selection_end:
					new_automation_points.append(Vector2(current_step - minimum_point_spacing, value))
				else:
					new_automation_points.append(Vector2(current_step, value))
		
		8: #extract envelope
			var cdpprogs = ConfigHandler.load_cdpprogs_settings()
			var cdpprogs_location = cdpprogs.location
			if selected_sound_file != null:
				#get the current time in hh-mm-ss format as default : causes file name issues
				var time_dict = Time.get_time_dict_from_system()
				# Pad with zeros to ensure two digits for hour, minute, second
				var hour = str(time_dict.hour).pad_zeros(2)
				var minute = str(time_dict.minute).pad_zeros(2)
				var second = str(time_dict.second).pad_zeros(2)
				var time_str = hour + "-" + minute + "-" + second
				
				var generated_output_brk = selected_sound_file.get_basename() + "_env_" + time_str + ".brk"
				generated_envelope_file = generated_output_brk
				
				automation_window.run_process.emit(cdpprogs_location + "/envel", ["extract", "2", selected_sound_file, generated_output_brk, "5", "-d0.04"], automation_window, true)
			else:
				load_sound_file_dialog.popup()
				
		9: #function generator
			function_error_label.hide()
			var expression = Expression.new()
			
			var function_to_evaluate = function_editor.text
			
			var uses_x_value = false
			if "x" in function_to_evaluate:
				uses_x_value = true
				
			var error
			if uses_x_value:
				error = expression.parse(function_to_evaluate, ["x"])
			else:
				error = expression.parse(function_to_evaluate)
			if error != OK:
				function_error_label.show()
			else:
				var number_of_points_to_generate = ((selection_end - selection_start) / point_spacing) + 1
				for i in range(number_of_points_to_generate):
					var generated_y
					if uses_x_value:
						var x = i / number_of_points_to_generate
						generated_y = expression.execute([x])
					else:
						generated_y = expression.execute()
					if generated_y is bool:
						generated_y = float(generated_y)
					if expression.has_execute_failed() or generated_y is not float or generated_y == INF:
						function_error_label.show()
						break
					generated_y = clamp(normalised_generation_to_value(generated_y), min_y, max_y)
					var new_x = selection_start + (point_spacing * i)
					new_automation_points.append(Vector2(new_x, generated_y))

	
	return new_automation_points
func generate_sine(step: float) -> float:
	var value = sin((step * cycle_count) + deg_to_rad(starting_phase))
	value = (value + 1) * 0.5
	value = normalised_generation_to_value(value)
	return value

func generate_triangle(step: float) -> float:
	step += 0.25 / cycle_count #offset starting phase so that wavecycle starts at "0" crossing
	var value = fposmod((step * cycle_count) + (starting_phase / 360), 1.0)
	value = 1 - (abs(2.0 * value - 1.0))
	value = normalised_generation_to_value(value)
	return value
	
func generate_square(current_automation_points: Array, selection_start: float, selection_end: float) -> void:
	return

	
func generate_noise(normalised_output = false) -> float:
	var rnd = rng.randf_range(0, 1)
	var value
	if normalised_output:
		value = rnd
	else:
		value = normalised_generation_to_value(rnd)
	return value
	
func generate_chaos(x: float, y: float, z: float) -> Array:
	for i in range(chaos_speed):
		var dx = (10 * (y - x)) * 0.005
		var dy = ((x * (28 - z)) - y) * 0.005
		var dz = ((x * y) - (z * 2.67)) * 0.005
		
		x += dx
		y += dy
		z += dz
		
	return [x, y, z]
	
func generate_drunk_walk(previous_value: float, step_size: float) -> float:
	var coin_flip = rng.randi_range(0, 1)
	var generated_value
	if coin_flip == 1:
		generated_value = previous_value + step_size
		if generated_value > 1:
			#bounce back by overstep amount
			generated_value = 1 - fmod(generated_value, 1)
	else:
		#abs causes bounce back if less than 0
		generated_value = abs(previous_value - step_size)
	return generated_value


func normalised_generation_to_value(t: float) -> float:
	if exponential:
		var log_min = log(range_min)
		var log_max = log(range_max)
		
		return exp(lerp(log_min, log_max, t))
	
	return lerp(range_min, range_max, t)

func populate_loaded_files(loaded_files: Array) -> void:
	loaded_sound_files = loaded_files
	
	sound_file_selector.clear()
	
	for file in loaded_files:
		sound_file_selector.add_item(file.get_file())
		
	sound_file_selector.add_item("Load file")
	
	if loaded_files.size() > 0:
		selected_sound_file = loaded_files[0]
	else:
		selected_sound_file = null
		_on_sound_file_selector_item_selected(0)


func _on_sound_file_selector_item_selected(index: int) -> void:
	if index <= loaded_sound_files.size() -1:
		selected_sound_file = loaded_sound_files[index]
	else:
		var interface_settings = ConfigHandler.load_interface_settings()
		var load_folder = interface_settings.last_used_input_folder
		if load_folder != "no_file" and DirAccess.open(load_folder) != null:
			load_sound_file_dialog.current_dir = load_folder
		
		load_sound_file_dialog.popup()


func _on_load_sound_file_file_selected(path: String) -> void:
	loaded_sound_files.append(path)
	selected_sound_file = path
	
	sound_file_selector.remove_item(sound_file_selector.item_count - 1)
	
	sound_file_selector.add_item(path.get_file())
	
	sound_file_selector.select(sound_file_selector.item_count - 1)
	
	sound_file_selector.add_item("Load file")
