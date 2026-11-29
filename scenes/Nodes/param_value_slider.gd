extends HSlider

@onready var automation_edit_popup = $PopupMenu

func init_loaded_slider() -> void:
	if self.has_meta("brk_data"): #check if it already has break data and set menu correctly (used when loading files)
		print("has brk data")
		automation_edit_popup.set_item_text(0, "Edit Automation")
		if automation_edit_popup.get_item_count() <= 1: #if it has automation data but no remove button, add it
			automation_edit_popup.add_item("Remove Automation", 1)
