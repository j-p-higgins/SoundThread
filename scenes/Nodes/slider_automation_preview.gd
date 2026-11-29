extends Control

#dummy values to prevent a crash incase values don't get passed to these for some reason
var exponential = false
var min_y = 0.
var max_y = 10.

var current_automation = []

#func _notification(what: int) -> void:
	#if what == NOTIFICATION_THEME_CHANGED:
		#self.theme_type_variation = "automation_window"

func automation_changed(new_automation: Array) -> void:
	current_automation = new_automation.duplicate()
	current_automation.sort_custom(sort_points)
	queue_redraw()

func _draw() -> void:
	
	var screen_points = []
	for point in current_automation:
		var screen_point = convert_to_screen_position(point)
		screen_points.append(screen_point)
	
	#draw dotted lines between point positions
	for i in range(current_automation.size() - 1):
		var point_a = screen_points[i]
		var point_b = screen_points[i + 1]
		
		if point_b.x < 0:
			continue
		
		if point_a.x > size.x:
			continue
		
		draw_line(point_a, point_b, get_theme_color("automation_line", "AutomationWindow"), 1.0, true)
	
func sort_points(a, b):
	return a.x < b.x
	

	
	
func convert_to_screen_position(automation_point: Vector2) -> Vector2:
	var point_x_pos = (automation_point.x / 100) * self.size.x
	var automation_y_value = automation_point.y
	
	var point_y_pos
	if !exponential:
		point_y_pos = self.size.y - (((automation_y_value - min_y) / (max_y - min_y)) * self.size.y)
	else:
		var log_min = log(min_y) / log(10)
		var log_max = log(max_y) / log(10)
		
		var log_value = log(automation_y_value) / log(10)
		
		var t = inverse_lerp(log_min, log_max, log_value)
		
		t = 1.0 - t
		
		point_y_pos = lerp(0.0, self.size.y, t)
	
	return Vector2(point_x_pos, point_y_pos)
	
