extends Window

signal costume_selected(costume_id: String)
signal counter_deco_selected(deco_id: String)
signal preset_clicked(slot_idx: int)
signal preset_cleared(slot_idx: int)
signal size_selected(px: int)
signal always_on_top_toggled(enabled: bool)
signal alternate_hands_toggled(enabled: bool)
signal show_counter_toggled(enabled: bool)
signal reset_counter_requested()
signal quit_requested()
signal task_added(title: String)
signal task_extended(task_id: String)
signal task_solved(task_id: String)
signal task_deleted(task_id: String)
signal test_reminder_requested()

const C_CARAMEL := Color(0.553, 0.365, 0.255, 1.0)
const C_CARAMEL_DARK := Color(0.431, 0.275, 0.188, 1.0)
const C_CREAM := Color(1.0, 0.973, 0.925, 1.0)
const C_CREAM_CARD := Color(0.976, 0.941, 0.878, 1.0)
const C_SAND := Color(0.945, 0.890, 0.800, 1.0)
const C_CIRCLE_BG := Color(0.953, 0.902, 0.827, 1.0)
const C_HONEY := Color(1.0, 0.851, 0.569, 1.0)
const C_HONEY_HOVER := Color(1.0, 0.890, 0.659, 1.0)
const C_COCOA := Color(0.353, 0.231, 0.157, 1.0)
const C_COCOA_MUTED := Color(0.545, 0.424, 0.337, 1.0)
const C_GOLD_ACTIVE := Color(0.973, 0.784, 0.275, 1.0)
const C_CARD_BORDER := Color(0.890, 0.831, 0.745, 1.0)
const C_SAGE := Color(0.847, 0.925, 0.784, 1.0)
const C_LILAC := Color(0.922, 0.886, 0.961, 1.0)

@onready var outer_frame: PanelContainer = $OuterFrame
@onready var sidebar: VBoxContainer = $OuterFrame/Layout/Sidebar
@onready var brand_label: Label = $OuterFrame/Layout/Sidebar/BrandLabel
@onready var status_label: Label = $OuterFrame/Layout/Sidebar/StatusLabel
@onready var custom_nav_btn: Button = $OuterFrame/Layout/Sidebar/CustomNavBtn
@onready var tasks_nav_btn: Button = $OuterFrame/Layout/Sidebar/TasksNavBtn
@onready var settings_nav_btn: Button = $OuterFrame/Layout/Sidebar/SettingsNavBtn
@onready var hide_btn: Button = $OuterFrame/Layout/Sidebar/HideBtn

@onready var main_card: PanelContainer = $OuterFrame/Layout/MainCard
@onready var top_strip: HBoxContainer = $OuterFrame/Layout/MainCard/MainVBox/TopStrip
@onready var top_title: Label = $OuterFrame/Layout/MainCard/MainVBox/TopStrip/TopTitle
@onready var close_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/TopStrip/CloseBtn

@onready var custom_page: VBoxContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage
@onready var preview_circle: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PreviewCol/PreviewCircle
@onready var preview_sprite: TextureRect = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PreviewCol/PreviewCircle/PreviewControl/PreviewSprite
@onready var preview_badge: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PreviewCol/PreviewCircle/PreviewControl/PreviewCounterBadge
@onready var preview_label: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PreviewCol/PreviewCircle/PreviewControl/PreviewCounterBadge/PreviewCounterLabel
@onready var test_tap_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PreviewCol/TestTapBtn
@onready var presets_title: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PresetsCol/PresetsTitle
@onready var preset_grid: GridContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PresetsCol/PresetGrid
@onready var setup_summary_label: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/TopSetupRow/PresetsCol/SetupSummaryLabel
@onready var category_pill_bg: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/CategoryPillBg
@onready var cat_costume_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/CategoryPillBg/CategoryBar/CatCostumeBtn
@onready var cat_keyboard_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/CategoryPillBg/CategoryBar/CatKeyboardBtn
@onready var cat_counter_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/CategoryPillBg/CategoryBar/CatCounterBtn
@onready var category_grid: GridContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/CustomPage/CategoryScroll/CategoryGrid

@onready var tasks_page: VBoxContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage
@onready var tasks_header_card: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/TasksHeaderCard
@onready var tasks_title: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/TasksHeaderCard/TasksHeaderVBox/TasksTitle
@onready var tasks_rule: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/TasksHeaderCard/TasksHeaderVBox/TasksRule
@onready var task_input: LineEdit = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/AddTaskRow/TaskInput
@onready var add_task_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/AddTaskRow/AddTaskBtn
@onready var tasks_status_label: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/TasksStatusRow/TasksStatusLabel
@onready var test_reminder_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/TasksStatusRow/TestReminderBtn
@onready var tasks_list: VBoxContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/TasksPage/TasksScroll/TasksList

@onready var settings_page: VBoxContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage
@onready var size_card: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/SizeCard
@onready var size_title: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeTitle
@onready var size_small_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeRow/SizeSmallBtn
@onready var size_med_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeRow/SizeMedBtn
@onready var size_large_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeRow/SizeLargeBtn
@onready var behavior_card: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/BehaviorCard
@onready var behavior_title: Label = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/BehaviorTitle
@onready var always_on_top_check: CheckBox = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/AlwaysOnTopCheck
@onready var alt_hands_check: CheckBox = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/AltHandsCheck
@onready var show_counter_check: CheckBox = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/ShowCounterCheck
@onready var actions_card: PanelContainer = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/ActionsCard
@onready var reset_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/ActionsCard/ActionsRow/ResetBtn
@onready var quit_btn: Button = $OuterFrame/Layout/MainCard/MainVBox/ContentArea/SettingsPage/ActionsCard/ActionsRow/QuitBtn

var _active_page: String = "customization"
var _active_category: String = "costume"
var _state_snapshot: Dictionary = {}
var _preview_toggle: bool = false
var _preview_reset_timer: float = 0.0
var _syncing_ui: bool = false
var _last_card_key: String = ""
var _rendered_task_signature: String = ""
var _rendered_preset_signature: String = ""
var _task_time_labels: Dictionary = {}


func _ready() -> void:
	close_requested.connect(hide)
	close_btn.pressed.connect(hide)
	hide_btn.pressed.connect(hide)
	_apply_cozy_theme()

	top_strip.gui_input.connect(_on_drag_region_input)
	sidebar.gui_input.connect(_on_drag_region_input)
	preview_circle.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_trigger_preview_tap()
	)

	custom_nav_btn.pressed.connect(func(): switch_page("customization"))
	tasks_nav_btn.pressed.connect(func(): switch_page("tasks"))
	settings_nav_btn.pressed.connect(func(): switch_page("settings"))

	cat_costume_btn.pressed.connect(func(): _switch_category("costume"))
	cat_keyboard_btn.pressed.connect(func(): _switch_category("keyboard"))
	cat_counter_btn.pressed.connect(func(): _switch_category("counter"))

	size_small_btn.pressed.connect(func(): size_selected.emit(192))
	size_med_btn.pressed.connect(func(): size_selected.emit(256))
	size_large_btn.pressed.connect(func(): size_selected.emit(384))

	always_on_top_check.toggled.connect(func(v: bool):
		if not _syncing_ui:
			always_on_top_toggled.emit(v)
	)
	alt_hands_check.toggled.connect(func(v: bool):
		if not _syncing_ui:
			alternate_hands_toggled.emit(v)
	)
	show_counter_check.toggled.connect(func(v: bool):
		if not _syncing_ui:
			show_counter_toggled.emit(v)
	)
	reset_btn.pressed.connect(func(): reset_counter_requested.emit())
	quit_btn.pressed.connect(func(): quit_requested.emit())

	test_tap_btn.pressed.connect(_trigger_preview_tap)
	add_task_btn.pressed.connect(_submit_new_task)
	task_input.text_submitted.connect(func(_t: String): _submit_new_task())
	test_reminder_btn.pressed.connect(func(): test_reminder_requested.emit())

	switch_page("customization")
	_switch_category("costume")


func _on_drag_region_input(event: InputEvent) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		DisplayServer.window_start_drag(get_window_id())


func _process(delta: float) -> void:
	if _preview_reset_timer > 0.0:
		_preview_reset_timer -= delta
		if _preview_reset_timer <= 0.0:
			_refresh_preview_sprite("idle")


func switch_page(page: String) -> void:
	_active_page = page
	custom_page.visible = (page == "customization")
	tasks_page.visible = (page == "tasks")
	settings_page.visible = (page == "settings")
	custom_nav_btn.button_pressed = (page == "customization")
	tasks_nav_btn.button_pressed = (page == "tasks")
	settings_nav_btn.button_pressed = (page == "settings")


func _switch_category(cat: String) -> void:
	_active_category = cat
	cat_costume_btn.button_pressed = (cat == "costume")
	cat_keyboard_btn.button_pressed = (cat == "keyboard")
	cat_counter_btn.button_pressed = (cat == "counter")
	_sync_category_cards(true)


func update_state(snap: Dictionary) -> void:
	_state_snapshot = snap
	_syncing_ui = true

	var tap_count: int = snap.get("tap_count", 0)
	var paused: bool = snap.get("counting_paused", false)
	var tasks: Array = snap.get("tasks", [])
	var solved: int = snap.get("solved_tasks", 0)
	var win_size: int = snap.get("window_size", 256)
	var costume_id: String = snap.get("costume", "classic")
	var deco_id: String = snap.get("counter_deco", "match_costume")

	if paused:
		status_label.text = "⏸ Paused for task\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.55))
	else:
		status_label.text = "● Counting active\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(0.95, 0.98, 0.88))

	tasks_nav_btn.text = "  Tasks (%d)" % tasks.size()

	size_small_btn.button_pressed = (win_size == 192)
	size_med_btn.button_pressed = (win_size == 256)
	size_large_btn.button_pressed = (win_size == 384)
	always_on_top_check.button_pressed = snap.get("always_on_top", true)
	alt_hands_check.button_pressed = snap.get("alternate_hands", true)
	show_counter_check.button_pressed = snap.get("show_counter", true)

	_refresh_preview_sprite("idle")
	preview_badge.visible = snap.get("show_counter", true)
	preview_label.text = ("⏸ " + TaskTapperData.format_count(tap_count)) if paused else TaskTapperData.format_count(tap_count)
	TaskTapperData.apply_counter_badge_style(preview_badge, preview_label, costume_id, deco_id, 192, paused)

	var c_label: String = TaskTapperData.COSTUMES.get(costume_id, TaskTapperData.COSTUMES["classic"])["label"]
	var d_label: String = TaskTapperData.COUNTER_DECORATIONS.get(deco_id, TaskTapperData.COUNTER_DECORATIONS["match_costume"])["label"]
	setup_summary_label.text = "Active: %s • %s • %d solved\nClick + to save setup • Right-click slot to clear" % [c_label, d_label, solved]

	_sync_presets_grid(snap.get("presets", []))
	_sync_category_cards(false)
	update_tasks_view(snap)
	_syncing_ui = false


func update_live_counters(tap_count: int, paused: bool, solved: int) -> void:
	_state_snapshot["tap_count"] = tap_count
	_state_snapshot["counting_paused"] = paused
	_state_snapshot["solved_tasks"] = solved

	var costume_id: String = _state_snapshot.get("costume", "classic")
	var deco_id: String = _state_snapshot.get("counter_deco", "match_costume")

	if paused:
		status_label.text = "⏸ Paused for task\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.55))
	else:
		status_label.text = "● Counting active\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(0.95, 0.98, 0.88))

	preview_label.text = ("⏸ " + TaskTapperData.format_count(tap_count)) if paused else TaskTapperData.format_count(tap_count)
	TaskTapperData.apply_counter_badge_style(preview_badge, preview_label, costume_id, deco_id, 192, paused)


func update_task_timers_only(snap: Dictionary) -> void:
	update_tasks_view(snap)


func _sync_presets_grid(presets: Array) -> void:
	var sig_parts: PackedStringArray = []
	for i in range(5):
		var slot = presets[i] if i < presets.size() else null
		if slot is Dictionary:
			sig_parts.append("%s:%s" % [str(slot.get("costume", "")), str(slot.get("counter_deco", ""))])
		else:
			sig_parts.append("EMPTY")
	var sig := "|".join(sig_parts)
	if sig == _rendered_preset_signature:
		return
	_rendered_preset_signature = sig

	for child in preset_grid.get_children():
		child.queue_free()

	for i in range(5):
		var slot_idx := i
		var slot = presets[i] if i < presets.size() else null
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(74, 74)
		btn.clip_contents = true
		_style_preset_button(btn, slot is Dictionary)

		if slot is Dictionary:
			var cid: String = str(slot.get("costume", "classic"))
			var did: String = str(slot.get("counter_deco", "match_costume"))
			var info: Dictionary = TaskTapperData.COSTUMES.get(cid, TaskTapperData.COSTUMES["classic"])
			var deco: Dictionary = TaskTapperData.resolve_deco(cid, did)

			var thumb := TextureRect.new()
			thumb.texture = info["idle"]
			thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			thumb.anchor_right = 1.0
			thumb.anchor_bottom = 1.0
			thumb.offset_left = 6
			thumb.offset_top = 6
			thumb.offset_right = -6
			thumb.offset_bottom = -10
			thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(thumb)

			var pip := Panel.new()
			var pip_s := StyleBoxFlat.new()
			pip_s.bg_color = deco["border"]
			pip_s.set_corner_radius_all(4)
			pip.add_theme_stylebox_override("panel", pip_s)
			pip.anchor_left = 0.5
			pip.anchor_right = 0.5
			pip.anchor_top = 1.0
			pip.anchor_bottom = 1.0
			pip.offset_left = -14
			pip.offset_top = -9
			pip.offset_right = 14
			pip.offset_bottom = -4
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(pip)
			btn.tooltip_text = "%s (%s) — Left-click to equip, Right-click to clear" % [info["label"], did]
		else:
			btn.text = "+"
			btn.add_theme_font_size_override("font_size", 28)
			btn.tooltip_text = "Save current Kuromi setup to Preset %d" % (slot_idx + 1)

		btn.pressed.connect(func(): preset_clicked.emit(slot_idx))
		btn.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
				preset_cleared.emit(slot_idx)
		)
		preset_grid.add_child(btn)


func update_tasks_view(snap: Dictionary) -> void:
	_state_snapshot = snap
	var tasks: Array = snap.get("tasks", [])
	var paused: bool = snap.get("counting_paused", false)
	var idle_sec: float = snap.get("idle_prompt_sec", 1800.0)
	var solved: int = snap.get("solved_tasks", 0)
	var pending_id: String = snap.get("pending_task_id", "")

	tasks_nav_btn.text = "  Tasks (%d)" % tasks.size()

	if paused:
		tasks_status_label.text = "⏸ Tap counting is PAUSED — Extend or Solve your task to resume! (Solved: %d)" % solved
		tasks_status_label.add_theme_color_override("font_color", Color(0.78, 0.34, 0.14))
	elif tasks.is_empty():
		tasks_status_label.text = "No tasks listed — Kuromi asks what's next in %s (counting active • Solved: %d)" % [
			TaskTapperData.format_duration(idle_sec), solved
		]
		tasks_status_label.add_theme_color_override("font_color", C_COCOA_MUTED)
	else:
		var soonest: float = 3600.0
		for t in tasks:
			soonest = minf(soonest, float(t.get("remaining_sec", 3600.0)))
		tasks_status_label.text = "Next task check-in in %s (Solved: %d)" % [
			TaskTapperData.format_duration(soonest), solved
		]
		tasks_status_label.add_theme_color_override("font_color", Color(0.24, 0.50, 0.24))

	var sig := _compute_task_signature(tasks, pending_id)
	if sig == _rendered_task_signature:
		for t in tasks:
			var tid: String = str(t.get("id", ""))
			if _task_time_labels.has(tid):
				var sub_lbl: Label = _task_time_labels[tid]
				if is_instance_valid(sub_lbl):
					var rem: float = float(t.get("remaining_sec", 3600.0))
					var is_due: bool = (tid == pending_id) or rem <= 0.0
					if is_due:
						sub_lbl.text = "Check-in due! Extend or Solve to resume counting."
						sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.34, 0.14))
					else:
						sub_lbl.text = "Check-in in %s" % TaskTapperData.format_duration(rem)
						sub_lbl.add_theme_color_override("font_color", C_COCOA_MUTED)
		return

	_rendered_task_signature = sig
	_task_time_labels.clear()
	for child in tasks_list.get_children():
		child.queue_free()

	if tasks.is_empty():
		var empty_card := _make_cream_card(false)
		var lbl := Label.new()
		lbl.text = "No active tasks yet!\nAdd a task above to get 1-hour Kuromi check-ins, or leave it empty for gentle 30-minute \"What's next?\" prompts."
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", C_COCOA_MUTED)
		lbl.add_theme_font_size_override("font_size", 13)
		empty_card.add_child(lbl)
		tasks_list.add_child(empty_card)
		return

	for t in tasks:
		var tid: String = str(t.get("id", ""))
		var title_txt: String = str(t.get("title", "Task"))
		var rem: float = float(t.get("remaining_sec", 3600.0))
		var is_due: bool = (tid == pending_id) or rem <= 0.0

		var card := _make_cream_card(is_due)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var title_lbl := Label.new()
		title_lbl.text = title_txt
		title_lbl.add_theme_font_size_override("font_size", 14)
		title_lbl.add_theme_color_override("font_color", C_COCOA)
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.add_theme_font_size_override("font_size", 12)
		if is_due:
			sub_lbl.text = "Check-in due! Extend or Solve to resume counting."
			sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.34, 0.14))
		else:
			sub_lbl.text = "Check-in in %s" % TaskTapperData.format_duration(rem)
			sub_lbl.add_theme_color_override("font_color", C_COCOA_MUTED)
		info.add_child(sub_lbl)
		_task_time_labels[tid] = sub_lbl

		var ext_btn := Button.new()
		ext_btn.text = "Extend +1h"
		_style_cozy_pill_button(ext_btn, C_HONEY, C_HONEY_HOVER, C_COCOA)
		ext_btn.pressed.connect(func(): task_extended.emit(tid))
		row.add_child(ext_btn)

		var solve_btn := Button.new()
		solve_btn.text = "Solve ✓"
		_style_cozy_pill_button(solve_btn, C_SAGE, Color(0.78, 0.89, 0.70), C_COCOA)
		solve_btn.pressed.connect(func(): task_solved.emit(tid))
		row.add_child(solve_btn)

		var del_btn := Button.new()
		del_btn.text = "✕"
		_style_cozy_pill_button(del_btn, C_SAND, Color(0.90, 0.82, 0.72), C_COCOA)
		del_btn.pressed.connect(func(): task_deleted.emit(tid))
		row.add_child(del_btn)

		tasks_list.add_child(card)


func _compute_task_signature(tasks: Array, pending_id: String) -> String:
	if tasks.is_empty():
		return "EMPTY"
	var parts: PackedStringArray = []
	for t in tasks:
		var tid: String = str(t.get("id", ""))
		var t_title: String = str(t.get("title", ""))
		var is_due: bool = (tid == pending_id) or float(t.get("remaining_sec", 3600.0)) <= 0.0
		parts.append("%s:%s:%s" % [tid, t_title, "1" if is_due else "0"])
	return "|".join(parts)


func _sync_category_cards(force: bool) -> void:
	var active_costume: String = _state_snapshot.get("costume", "classic")
	var active_deco: String = _state_snapshot.get("counter_deco", "match_costume")
	var key := "%s|%s|%s" % [_active_category, active_costume, active_deco]
	if not force and key == _last_card_key:
		return
	_last_card_key = key
	_rebuild_category_cards()


func _rebuild_category_cards() -> void:
	for child in category_grid.get_children():
		child.queue_free()

	var active_costume: String = _state_snapshot.get("costume", "classic")
	var active_deco: String = _state_snapshot.get("counter_deco", "match_costume")

	if _active_category == "costume":
		category_grid.columns = 4
		for cid in TaskTapperData.COSTUME_ORDER:
			var info: Dictionary = TaskTapperData.COSTUMES[cid]
			var is_active: bool = (str(cid) == active_costume)
			var card_btn := _make_square_item_card(info["label"], is_active, C_SAGE)

			var thumb := TextureRect.new()
			thumb.texture = info["idle"]
			thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			thumb.anchor_right = 1.0
			thumb.anchor_bottom = 1.0
			thumb.offset_left = 4
			thumb.offset_top = 4
			thumb.offset_right = -4
			thumb.offset_bottom = -4
			thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_btn.get_node("InnerBg").add_child(thumb)

			card_btn.pressed.connect(func(): costume_selected.emit(str(cid)))
			category_grid.add_child(card_btn)

	elif _active_category == "keyboard":
		category_grid.columns = 4
		var kb: Dictionary = TaskTapperData.KEYBOARD_SKINS["default"]
		var kb_btn := _make_square_item_card(kb["label"], true, C_SAND)
		var kb_icon := Label.new()
		kb_icon.text = "⌨"
		kb_icon.add_theme_font_size_override("font_size", 34)
		kb_icon.add_theme_color_override("font_color", C_COCOA)
		kb_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kb_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		kb_icon.anchor_right = 1.0
		kb_icon.anchor_bottom = 1.0
		kb_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kb_btn.get_node("InnerBg").add_child(kb_icon)
		category_grid.add_child(kb_btn)

		var soon_btn := _make_square_item_card("Coming Soon", false, C_CREAM_CARD)
		soon_btn.disabled = true
		var soon_lbl := Label.new()
		soon_lbl.text = "+"
		soon_lbl.add_theme_font_size_override("font_size", 28)
		soon_lbl.add_theme_color_override("font_color", C_COCOA_MUTED)
		soon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		soon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		soon_lbl.anchor_right = 1.0
		soon_lbl.anchor_bottom = 1.0
		soon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		soon_btn.get_node("InnerBg").add_child(soon_lbl)
		category_grid.add_child(soon_btn)

	elif _active_category == "counter":
		category_grid.columns = 4
		for did in TaskTapperData.COUNTER_DECO_ORDER:
			var info: Dictionary = TaskTapperData.COUNTER_DECORATIONS[did]
			var is_active: bool = (str(did) == active_deco)
			var card_btn := _make_square_item_card(info["label"], is_active, C_LILAC)

			var center := CenterContainer.new()
			center.anchor_right = 1.0
			center.anchor_bottom = 1.0
			center.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_btn.get_node("InnerBg").add_child(center)

			var sample_badge := PanelContainer.new()
			sample_badge.custom_minimum_size = Vector2(64, 32)
			sample_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sample_lbl := Label.new()
			sample_lbl.text = "123"
			sample_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sample_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			sample_badge.add_child(sample_lbl)
			TaskTapperData.apply_counter_badge_style(sample_badge, sample_lbl, active_costume, str(did), 256, false)
			center.add_child(sample_badge)

			card_btn.pressed.connect(func(): counter_deco_selected.emit(str(did)))
			category_grid.add_child(card_btn)


func _make_square_item_card(item_name: String, highlighted: bool, inner_tint: Color) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(126, 134)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color.WHITE
	normal.border_color = C_GOLD_ACTIVE if highlighted else C_CARD_BORDER
	normal.set_border_width_all(3 if highlighted else 1)
	normal.set_corner_radius_all(14)
	if highlighted:
		normal.shadow_color = Color(0.973, 0.784, 0.275, 0.50)
		normal.shadow_size = 6

	var hover := normal.duplicate()
	hover.bg_color = Color(1.0, 0.992, 0.969, 1.0)
	hover.border_color = C_GOLD_ACTIVE if highlighted else C_CARAMEL

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_stylebox_override("disabled", normal)

	var vbox := VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.offset_left = 8
	vbox.offset_top = 8
	vbox.offset_right = -8
	vbox.offset_bottom = -8
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vbox)

	var inner := Panel.new()
	inner.name = "InnerBg"
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_s := StyleBoxFlat.new()
	inner_s.bg_color = inner_tint
	inner_s.set_corner_radius_all(10)
	inner.add_theme_stylebox_override("panel", inner_s)
	vbox.add_child(inner)
	# Keep a direct node path via get_node("InnerBg")? InnerBg is inside VBox, so alias on btn metadata:
	# Wait: card_btn.get_node("InnerBg") would fail if InnerBg is inside VBox! Move InnerBg or use unique name?
	# Even simpler: don't nest under VBox, anchor InnerBg directly on btn!
	vbox.remove_child(inner)
	vbox.queue_free()

	inner.anchor_right = 1.0
	inner.anchor_bottom = 1.0
	inner.offset_left = 8
	inner.offset_top = 8
	inner.offset_right = -8
	inner.offset_bottom = -30
	btn.add_child(inner)

	var lbl := Label.new()
	lbl.text = item_name
	lbl.anchor_top = 1.0
	lbl.anchor_bottom = 1.0
	lbl.anchor_right = 1.0
	lbl.offset_left = 6
	lbl.offset_top = -26
	lbl.offset_right = -6
	lbl.offset_bottom = -4
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", C_COCOA)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(lbl)

	return btn


func _trigger_preview_tap() -> void:
	_preview_toggle = not _preview_toggle
	_refresh_preview_sprite("right" if _preview_toggle else "left")
	_preview_reset_timer = 0.14


func _refresh_preview_sprite(pose_key: String) -> void:
	var costume_id: String = _state_snapshot.get("costume", "classic")
	var set_data: Dictionary = TaskTapperData.COSTUMES.get(costume_id, TaskTapperData.COSTUMES["classic"])
	preview_sprite.texture = set_data.get(pose_key, set_data["idle"])


func _submit_new_task() -> void:
	var txt := task_input.text.strip_edges()
	if txt.is_empty():
		return
	task_input.text = ""
	task_added.emit(txt)


func _make_cream_card(highlighted: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color.WHITE
	s.border_color = C_GOLD_ACTIVE if highlighted else C_CARD_BORDER
	s.set_border_width_all(2 if highlighted else 1)
	s.set_corner_radius_all(12)
	s.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", s)
	return card


func _style_preset_button(btn: Button, filled: bool) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = Color.WHITE if filled else Color(0.953, 0.902, 0.827, 0.75)
	n.border_color = C_CARD_BORDER
	n.set_border_width_all(2 if filled else 1)
	n.set_corner_radius_all(16)
	var h := n.duplicate()
	h.border_color = C_GOLD_ACTIVE
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_color_override("font_color", Color(0.76, 0.67, 0.56))
	btn.add_theme_color_override("font_hover_color", C_CARAMEL)
	btn.add_theme_color_override("font_pressed_color", C_CARAMEL)


func _style_cozy_pill_button(btn: Button, bg: Color, bg_hover: Color, fg: Color, radius: int = 12) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = bg
	n.set_corner_radius_all(radius)
	n.content_margin_left = 12
	n.content_margin_right = 12
	n.content_margin_top = 4
	n.content_margin_bottom = 4
	var h := n.duplicate()
	h.bg_color = bg_hover
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_focus_color", fg)


func _style_sidebar_nav(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.set_corner_radius_all(18)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1.0, 1.0, 1.0, 0.14)
	hover.set_corner_radius_all(18)
	var active := StyleBoxFlat.new()
	active.bg_color = C_HONEY
	active.set_corner_radius_all(18)
	active.shadow_color = Color(0, 0, 0, 0.14)
	active.shadow_size = 3
	active.shadow_offset = Vector2(0, 2)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", active)
	btn.add_theme_stylebox_override("hover_pressed", active)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.90))
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", C_COCOA)
	btn.add_theme_color_override("font_hover_pressed_color", C_COCOA)
	btn.add_theme_font_size_override("font_size", 14)


func _style_category_tab(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.set_corner_radius_all(14)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1.0, 0.98, 0.94, 0.55)
	hover.set_corner_radius_all(14)
	var active := StyleBoxFlat.new()
	active.bg_color = C_HONEY
	active.set_corner_radius_all(14)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", active)
	btn.add_theme_stylebox_override("hover_pressed", active)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_color_override("font_color", C_COCOA_MUTED)
	btn.add_theme_color_override("font_hover_color", C_COCOA)
	btn.add_theme_color_override("font_pressed_color", C_COCOA)
	btn.add_theme_color_override("font_hover_pressed_color", C_COCOA)
	btn.add_theme_font_size_override("font_size", 13)


func _apply_cozy_theme() -> void:
	var frame_s := StyleBoxFlat.new()
	frame_s.bg_color = C_CARAMEL
	frame_s.border_color = C_CARAMEL_DARK
	frame_s.set_border_width_all(3)
	frame_s.set_corner_radius_all(22)
	frame_s.set_content_margin_all(12)
	outer_frame.add_theme_stylebox_override("panel", frame_s)

	var card_s := StyleBoxFlat.new()
	card_s.bg_color = C_CREAM
	card_s.set_corner_radius_all(18)
	card_s.content_margin_left = 18
	card_s.content_margin_right = 18
	card_s.content_margin_top = 12
	card_s.content_margin_bottom = 16
	main_card.add_theme_stylebox_override("panel", card_s)

	brand_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.62))
	brand_label.add_theme_color_override("font_outline_color", Color(0.353, 0.212, 0.133))
	brand_label.add_theme_constant_override("outline_size", 4)

	top_title.add_theme_color_override("font_color", C_COCOA_MUTED)
	presets_title.add_theme_color_override("font_color", C_COCOA_MUTED)
	setup_summary_label.add_theme_color_override("font_color", C_COCOA_MUTED)

	var circle_s := StyleBoxFlat.new()
	circle_s.bg_color = C_CIRCLE_BG
	circle_s.border_color = Color(0.90, 0.83, 0.74)
	circle_s.set_border_width_all(2)
	circle_s.set_corner_radius_all(77)
	preview_circle.add_theme_stylebox_override("panel", circle_s)

	var pill_bg := StyleBoxFlat.new()
	pill_bg.bg_color = C_SAND
	pill_bg.set_corner_radius_all(16)
	pill_bg.set_content_margin_all(4)
	category_pill_bg.add_theme_stylebox_override("panel", pill_bg)

	for nav in [custom_nav_btn, tasks_nav_btn, settings_nav_btn, hide_btn]:
		_style_sidebar_nav(nav)

	for tab in [cat_costume_btn, cat_keyboard_btn, cat_counter_btn]:
		_style_category_tab(tab)

	_style_cozy_pill_button(close_btn, Color(0.753, 0.494, 0.365), Color(0.84, 0.56, 0.42), Color.WHITE, 10)
	_style_cozy_pill_button(test_tap_btn, Color(0.831, 0.808, 0.776), Color(0.76, 0.73, 0.70), C_COCOA, 14)
	_style_cozy_pill_button(add_task_btn, C_HONEY, C_HONEY_HOVER, C_COCOA, 12)
	_style_cozy_pill_button(test_reminder_btn, C_SAND, Color(0.90, 0.82, 0.72), C_COCOA, 12)

	var header_s := StyleBoxFlat.new()
	header_s.bg_color = C_SAND
	header_s.set_corner_radius_all(14)
	header_s.set_content_margin_all(12)
	tasks_header_card.add_theme_stylebox_override("panel", header_s)
	tasks_title.add_theme_color_override("font_color", C_COCOA)
	tasks_rule.add_theme_color_override("font_color", C_COCOA_MUTED)

	var input_s := StyleBoxFlat.new()
	input_s.bg_color = Color.WHITE
	input_s.border_color = C_CARD_BORDER
	input_s.set_border_width_all(2)
	input_s.set_corner_radius_all(12)
	input_s.content_margin_left = 10
	input_s.content_margin_right = 10
	task_input.add_theme_stylebox_override("normal", input_s)
	task_input.add_theme_stylebox_override("focus", input_s)
	task_input.add_theme_color_override("font_color", C_COCOA)
	task_input.add_theme_color_override("font_placeholder_color", C_COCOA_MUTED)
	task_input.add_theme_color_override("caret_color", C_COCOA)

	for scard in [size_card, behavior_card, actions_card]:
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color.WHITE
		cs.border_color = C_CARD_BORDER
		cs.set_border_width_all(1)
		cs.set_corner_radius_all(14)
		cs.set_content_margin_all(14)
		scard.add_theme_stylebox_override("panel", cs)

	size_title.add_theme_color_override("font_color", C_COCOA)
	behavior_title.add_theme_color_override("font_color", C_COCOA)

	for sbtn in [size_small_btn, size_med_btn, size_large_btn]:
		var sn := StyleBoxFlat.new()
		sn.bg_color = C_SAND
		sn.set_corner_radius_all(12)
		var sa := sn.duplicate()
		sa.bg_color = C_HONEY
		sbtn.add_theme_stylebox_override("normal", sn)
		sbtn.add_theme_stylebox_override("hover", sa)
		sbtn.add_theme_stylebox_override("pressed", sa)
		sbtn.add_theme_stylebox_override("hover_pressed", sa)
		sbtn.add_theme_color_override("font_color", C_COCOA)
		sbtn.add_theme_color_override("font_hover_color", C_COCOA)
		sbtn.add_theme_color_override("font_pressed_color", C_COCOA)
		sbtn.add_theme_color_override("font_hover_pressed_color", C_COCOA)

	for chk in [always_on_top_check, alt_hands_check, show_counter_check]:
		chk.add_theme_color_override("font_color", C_COCOA)
		chk.add_theme_color_override("font_hover_color", C_COCOA)
		chk.add_theme_color_override("font_pressed_color", C_COCOA)
		chk.add_theme_color_override("font_hover_pressed_color", C_COCOA)
		chk.add_theme_color_override("font_focus_color", C_COCOA)

	_style_cozy_pill_button(reset_btn, C_SAND, Color(0.90, 0.82, 0.72), C_COCOA, 12)
	_style_cozy_pill_button(quit_btn, Color(0.86, 0.45, 0.39), Color(0.92, 0.52, 0.45), Color.WHITE, 12)
