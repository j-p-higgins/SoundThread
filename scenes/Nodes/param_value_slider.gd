extends HSlider

@onready var automation_edit_popup = $PopupMenu
@onready var automation_preview_generator = $AutomationPreview/AutomationPreviewGenerator

func init_loaded_slider() -> void:
	if self.has_meta("brk_data"): #check if it already has break data and set menu correctly (used when loading files)
		var automation_data = self.get_meta("brk_data")
		automation_edit_popup.set_item_text(0, "Edit Automation")
		if automation_edit_popup.get_item_count() <= 1: #if it has automation data but no remove button, add it
			automation_edit_popup.add_item("Remove Automation", 1)
		
		var automation_point_count = automation_data.size()
		if automation_point_count > 1:
			if automation_data[1].x == 700:
				#old automation data from original soundthread reformat to maintain backwards compatibility
				automation_data = reformat_old_automation(automation_data)
				self.set_meta("brk_data", automation_data)
			automation_preview_generator.automation_changed(automation_data)

func reformat_old_automation(old_automation: Array) -> Array:
	var min_y = self.min_value
	var max_y = self.max_value
	var exponential = self.exp_edit
	
	var reformatted_automation = []
	
	for point in old_automation:
		var new_x = remap(point.x, 0, 700, 0, 100)
		var normalised_y = remap(point.y, 255, 0, 0, 1)
		var new_y = normalised_generation_to_value(normalised_y, exponential, min_y, max_y)
		reformatted_automation.append(Vector2(new_x, new_y))

	return reformatted_automation

func normalised_generation_to_value(t: float, exponential: bool, min_y: float, max_y: float) -> float:
	if exponential:
		var log_min = log(min_y)
		var log_max = log(max_y)
		
		return exp(lerp(log_min, log_max, t))
	
	return lerp(min_y, max_y, t)
