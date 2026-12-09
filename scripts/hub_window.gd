extends Window

signal costume_selected(costume_id: String)
signal counter_deco_selected(deco_id: String)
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

@onready var root_bg: PanelContainer = $RootBg
@onready var sidebar: PanelContainer = $RootBg/Layout/Sidebar
@onready var status_label: Label = $RootBg/Layout/Sidebar/SidebarVBox/StatusLabel
@onready var custom_nav_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/CustomNavBtn
@onready var tasks_nav_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/TasksNavBtn
@onready var size_small_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/SizeRow/SizeSmallBtn
@onready var size_med_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/SizeRow/SizeMedBtn
@onready var size_large_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/SizeRow/SizeLargeBtn
@onready var always_on_top_check: CheckBox = $RootBg/Layout/Sidebar/SidebarVBox/AlwaysOnTopCheck
@onready var alt_hands_check: CheckBox = $RootBg/Layout/Sidebar/SidebarVBox/AltHandsCheck
@onready var show_counter_check: CheckBox = $RootBg/Layout/Sidebar/SidebarVBox/ShowCounterCheck
@onready var reset_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/BottomBtns/ResetBtn
@onready var quit_btn: Button = $RootBg/Layout/Sidebar/SidebarVBox/BottomBtns/QuitBtn

@onready var custom_page: VBoxContainer = $RootBg/Layout/ContentArea/CustomPage
@onready var preview_card: PanelContainer = $RootBg/Layout/ContentArea/CustomPage/PreviewCard
@onready var preview_box: PanelContainer = $RootBg/Layout/ContentArea/CustomPage/PreviewCard/PreviewHBox/PreviewBox
@onready var preview_sprite: TextureRect = $RootBg/Layout/ContentArea/CustomPage/PreviewCard/PreviewHBox/PreviewBox/PreviewControl/PreviewSprite
@onready var preview_badge: PanelContainer = $RootBg/Layout/ContentArea/CustomPage/PreviewCard/PreviewHBox/PreviewBox/PreviewControl/PreviewCounterBadge
@onready var preview_label: Label = $RootBg/Layout/ContentArea/CustomPage/PreviewCard/PreviewHBox/PreviewBox/PreviewControl/PreviewCounterBadge/PreviewCounterLabel
@onready var setup_details: Label = $RootBg/Layout/ContentArea/CustomPage/PreviewCard/PreviewHBox/SetupSummary/SetupDetails
@onready var test_tap_btn: Button = $RootBg/Layout/ContentArea/CustomPage/PreviewCard/PreviewHBox/SetupSummary/TestTapBtn
@onready var cat_costume_btn: Button = $RootBg/Layout/ContentArea/CustomPage/CategoryBar/CatCostumeBtn
@onready var cat_keyboard_btn: Button = $RootBg/Layout/ContentArea/CustomPage/CategoryBar/CatKeyboardBtn
@onready var cat_counter_btn: Button = $RootBg/Layout/ContentArea/CustomPage/CategoryBar/CatCounterBtn
@onready var category_grid: GridContainer = $RootBg/Layout/ContentArea/CustomPage/CategoryScroll/CategoryGrid

@onready var tasks_page: VBoxContainer = $RootBg/Layout/ContentArea/TasksPage
@onready var tasks_header_card: PanelContainer = $RootBg/Layout/ContentArea/TasksPage/TasksHeaderCard
@onready var task_input: LineEdit = $RootBg/Layout/ContentArea/TasksPage/AddTaskRow/TaskInput
@onready var add_task_btn: Button = $RootBg/Layout/ContentArea/TasksPage/AddTaskRow/AddTaskBtn
@onready var tasks_status_label: Label = $RootBg/Layout/ContentArea/TasksPage/TasksStatusRow/TasksStatusLabel
@onready var test_reminder_btn: Button = $RootBg/Layout/ContentArea/TasksPage/TasksStatusRow/TestReminderBtn
@onready var tasks_list: VBoxContainer = $RootBg/Layout/ContentArea/TasksPage/TasksScroll/TasksList

var _active_page: String = "customization"
var _active_category: String = "costume"
var _state_snapshot: Dictionary = {}
var _preview_toggle: bool = false
var _preview_reset_timer: float = 0.0
var _syncing_ui: bool = false
var _last_card_key: String = ""
var _rendered_task_signature: String = ""
var _task_time_labels: Dictionary = {}


func _ready() -> void:
	close_requested.connect(hide)
	_apply_cozy_theme()

	custom_nav_btn.pressed.connect(func(): switch_page("customization"))
	tasks_nav_btn.pressed.connect(func(): switch_page("tasks"))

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


func _process(delta: float) -> void:
	if _preview_reset_timer > 0.0:
		_preview_reset_timer -= delta
		if _preview_reset_timer <= 0.0:
			_refresh_preview_sprite("idle")


func switch_page(page: String) -> void:
	_active_page = page
	custom_page.visible = (page == "customization")
	tasks_page.visible = (page == "tasks")
	custom_nav_btn.button_pressed = (page == "customization")
	tasks_nav_btn.button_pressed = (page == "tasks")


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
		status_label.add_theme_color_override("font_color", Color(1.0, 0.74, 0.42))
	else:
		status_label.text = "● Counting active\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(0.68, 0.94, 0.78))

	tasks_nav_btn.text = "Tasks (%d)" % tasks.size()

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
	var k_label: String = TaskTapperData.KEYBOARD_SKINS["default"]["label"]
	setup_details.text = "Costume: %s\nKeyboard: %s\nCounter: %s\nTotal Taps: %s   •   Solved: %d" % [
		c_label, k_label, d_label, TaskTapperData.format_count(tap_count), solved
	]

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
		status_label.add_theme_color_override("font_color", Color(1.0, 0.74, 0.42))
	else:
		status_label.text = "● Counting active\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(0.68, 0.94, 0.78))

	preview_label.text = ("⏸ " + TaskTapperData.format_count(tap_count)) if paused else TaskTapperData.format_count(tap_count)
	TaskTapperData.apply_counter_badge_style(preview_badge, preview_label, costume_id, deco_id, 192, paused)

	var c_label: String = TaskTapperData.COSTUMES.get(costume_id, TaskTapperData.COSTUMES["classic"])["label"]
	var d_label: String = TaskTapperData.COUNTER_DECORATIONS.get(deco_id, TaskTapperData.COUNTER_DECORATIONS["match_costume"])["label"]
	var k_label: String = TaskTapperData.KEYBOARD_SKINS["default"]["label"]
	setup_details.text = "Costume: %s\nKeyboard: %s\nCounter: %s\nTotal Taps: %s   •   Solved: %d" % [
		c_label, k_label, d_label, TaskTapperData.format_count(tap_count), solved
	]


func update_task_timers_only(snap: Dictionary) -> void:
	update_tasks_view(snap)


func update_tasks_view(snap: Dictionary) -> void:
	_state_snapshot = snap
	var tasks: Array = snap.get("tasks", [])
	var paused: bool = snap.get("counting_paused", false)
	var idle_sec: float = snap.get("idle_prompt_sec", 1800.0)
	var solved: int = snap.get("solved_tasks", 0)
	var pending_id: String = snap.get("pending_task_id", "")

	tasks_nav_btn.text = "Tasks (%d)" % tasks.size()

	if paused:
		tasks_status_label.text = "⏸ Tap counting is PAUSED — Extend or Solve your task to resume! (Solved: %d)" % solved
		tasks_status_label.add_theme_color_override("font_color", Color(1.0, 0.74, 0.42))
	elif tasks.is_empty():
		tasks_status_label.text = "No tasks listed — Kuromi asks what's next in %s (counting active • Solved: %d)" % [
			TaskTapperData.format_duration(idle_sec), solved
		]
		tasks_status_label.add_theme_color_override("font_color", Color(0.84, 0.78, 0.96))
	else:
		var soonest: float = 3600.0
		for t in tasks:
			soonest = minf(soonest, float(t.get("remaining_sec", 3600.0)))
		tasks_status_label.text = "Next task check-in in %s (Solved: %d)" % [
			TaskTapperData.format_duration(soonest), solved
		]
		tasks_status_label.add_theme_color_override("font_color", Color(0.68, 0.94, 0.78))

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
						sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.74, 0.42))
					else:
						sub_lbl.text = "Check-in in %s" % TaskTapperData.format_duration(rem)
						sub_lbl.add_theme_color_override("font_color", Color(0.75, 0.70, 0.85))
		return

	_rendered_task_signature = sig
	_task_time_labels.clear()
	for child in tasks_list.get_children():
		child.queue_free()

	if tasks.is_empty():
		var empty_card := _make_card(false)
		var lbl := Label.new()
		lbl.text = "No active tasks yet!\nAdd a task above to get 1-hour Kuromi check-ins, or leave it empty for gentle 30-minute \"What's next?\" prompts."
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", Color(0.82, 0.77, 0.90))
		lbl.add_theme_font_size_override("font_size", 13)
		empty_card.add_child(lbl)
		tasks_list.add_child(empty_card)
		return

	for t in tasks:
		var tid: String = str(t.get("id", ""))
		var title: String = str(t.get("title", "Task"))
		var rem: float = float(t.get("remaining_sec", 3600.0))
		var is_due := (tid == pending_id) or rem <= 0.0

		var card := _make_card(is_due)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var title_lbl := Label.new()
		title_lbl.text = title
		title_lbl.add_theme_font_size_override("font_size", 14)
		title_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.98))
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.add_theme_font_size_override("font_size", 12)
		if is_due:
			sub_lbl.text = "Check-in due! Extend or Solve to resume counting."
			sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.74, 0.42))
		else:
			sub_lbl.text = "Check-in in %s" % TaskTapperData.format_duration(rem)
			sub_lbl.add_theme_color_override("font_color", Color(0.75, 0.70, 0.85))
		info.add_child(sub_lbl)
		_task_time_labels[tid] = sub_lbl

		var ext_btn := Button.new()
		ext_btn.text = "Extend +1h"
		ext_btn.pressed.connect(func(): task_extended.emit(tid))
		row.add_child(ext_btn)

		var solve_btn := Button.new()
		solve_btn.text = "Solve ✓"
		solve_btn.pressed.connect(func(): task_solved.emit(tid))
		row.add_child(solve_btn)

		var del_btn := Button.new()
		del_btn.text = "✕"
		del_btn.pressed.connect(func(): task_deleted.emit(tid))
		row.add_child(del_btn)

		tasks_list.add_child(card)


func _compute_task_signature(tasks: Array, pending_id: String) -> String:
	if tasks.is_empty():
		return "EMPTY"
	var parts: PackedStringArray = []
	for t in tasks:
		var tid: String = str(t.get("id", ""))
		var title: String = str(t.get("title", ""))
		var is_due: bool = (tid == pending_id) or float(t.get("remaining_sec", 3600.0)) <= 0.0
		parts.append("%s:%s:%s" % [tid, title, "1" if is_due else "0"])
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
		category_grid.columns = 2
		for cid in TaskTapperData.COSTUME_ORDER:
			var info: Dictionary = TaskTapperData.COSTUMES[cid]
			var is_active: bool = (str(cid) == active_costume)
			var card := _make_card(is_active)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

			var hbox := HBoxContainer.new()
			hbox.add_theme_constant_override("separation", 12)
			card.add_child(hbox)

			var thumb := TextureRect.new()
			thumb.custom_minimum_size = Vector2(60, 60)
			thumb.texture = info["idle"]
			thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hbox.add_child(thumb)

			var vbox := VBoxContainer.new()
			vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_theme_constant_override("separation", 4)
			hbox.add_child(vbox)

			var t_lbl := Label.new()
			t_lbl.text = info["label"]
			t_lbl.add_theme_font_size_override("font_size", 14)
			vbox.add_child(t_lbl)

			var s_lbl := Label.new()
			s_lbl.text = info["subtitle"]
			s_lbl.add_theme_font_size_override("font_size", 11)
			s_lbl.add_theme_color_override("font_color", Color(0.76, 0.71, 0.86))
			s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox.add_child(s_lbl)

			var btn := Button.new()
			btn.text = "Equipped" if is_active else "Equip"
			btn.disabled = is_active
			btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			btn.pressed.connect(func(): costume_selected.emit(cid))
			vbox.add_child(btn)

			category_grid.add_child(card)

	elif _active_category == "keyboard":
		category_grid.columns = 2
		var kb: Dictionary = TaskTapperData.KEYBOARD_SKINS["default"]
		var card := _make_card(true)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)
		var l1 := Label.new()
		l1.text = kb["label"]
		l1.add_theme_font_size_override("font_size", 14)
		vbox.add_child(l1)
		var l2 := Label.new()
		l2.text = kb["subtitle"]
		l2.add_theme_font_size_override("font_size", 12)
		l2.add_theme_color_override("font_color", Color(0.76, 0.71, 0.86))
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(l2)
		var eq := Button.new()
		eq.text = "Equipped"
		eq.disabled = true
		eq.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		vbox.add_child(eq)
		category_grid.add_child(card)

		var soon := _make_card(false)
		soon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var svbox := VBoxContainer.new()
		svbox.add_theme_constant_override("separation", 6)
		soon.add_child(svbox)
		var sl1 := Label.new()
		sl1.text = "More Keyboard Skins"
		sl1.add_theme_font_size_override("font_size", 14)
		svbox.add_child(sl1)
		var sl2 := Label.new()
		sl2.text = "Custom keyboard themes are coming soon! This tab is ready for new skins."
		sl2.add_theme_font_size_override("font_size", 12)
		sl2.add_theme_color_override("font_color", Color(0.76, 0.71, 0.86))
		sl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		svbox.add_child(sl2)
		category_grid.add_child(soon)

	elif _active_category == "counter":
		category_grid.columns = 2
		for did in TaskTapperData.COUNTER_DECO_ORDER:
			var info: Dictionary = TaskTapperData.COUNTER_DECORATIONS[did]
			var is_active: bool = (str(did) == active_deco)
			var card := _make_card(is_active)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

			var hbox := HBoxContainer.new()
			hbox.add_theme_constant_override("separation", 12)
			card.add_child(hbox)

			var sample_badge := PanelContainer.new()
			sample_badge.custom_minimum_size = Vector2(56, 30)
			sample_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var sample_lbl := Label.new()
			sample_lbl.text = "123"
			sample_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sample_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			sample_badge.add_child(sample_lbl)
			TaskTapperData.apply_counter_badge_style(sample_badge, sample_lbl, active_costume, did, 256, false)
			hbox.add_child(sample_badge)

			var vbox := VBoxContainer.new()
			vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_theme_constant_override("separation", 4)
			hbox.add_child(vbox)

			var t_lbl := Label.new()
			t_lbl.text = info["label"]
			t_lbl.add_theme_font_size_override("font_size", 14)
			vbox.add_child(t_lbl)

			var s_lbl := Label.new()
			s_lbl.text = info["subtitle"]
			s_lbl.add_theme_font_size_override("font_size", 11)
			s_lbl.add_theme_color_override("font_color", Color(0.76, 0.71, 0.86))
			s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox.add_child(s_lbl)

			var btn := Button.new()
			btn.text = "Equipped" if is_active else "Use Style"
			btn.disabled = is_active
			btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			btn.pressed.connect(func(): counter_deco_selected.emit(did))
			vbox.add_child(btn)

			category_grid.add_child(card)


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


func _make_card(highlighted: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.165, 0.133, 0.227, 1.0) if highlighted else Color(0.137, 0.110, 0.188, 1.0)
	s.border_color = Color(1.0, 0.549, 0.776, 1.0) if highlighted else Color(0.251, 0.204, 0.341, 1.0)
	s.set_border_width_all(2 if highlighted else 1)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(10)
	card.add_theme_stylebox_override("panel", s)
	return card


func _apply_cozy_theme() -> void:
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.090, 0.075, 0.125, 1.0)
	bg_style.set_content_margin_all(14)
	root_bg.add_theme_stylebox_override("panel", bg_style)

	var side_style := StyleBoxFlat.new()
	side_style.bg_color = Color(0.122, 0.098, 0.169, 1.0)
	side_style.border_color = Color(0.243, 0.196, 0.329, 1.0)
	side_style.set_border_width_all(1)
	side_style.set_corner_radius_all(10)
	side_style.set_content_margin_all(12)
	sidebar.add_theme_stylebox_override("panel", side_style)

	for p in [preview_card, tasks_header_card]:
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color(0.129, 0.106, 0.180, 1.0)
		cs.border_color = Color(0.243, 0.196, 0.329, 1.0)
		cs.set_border_width_all(1)
		cs.set_corner_radius_all(10)
		cs.set_content_margin_all(12)
		p.add_theme_stylebox_override("panel", cs)

	var pb_style := StyleBoxFlat.new()
	pb_style.bg_color = Color(0.082, 0.067, 0.114, 1.0)
	pb_style.border_color = Color(0.282, 0.227, 0.384, 1.0)
	pb_style.set_border_width_all(1)
	pb_style.set_corner_radius_all(10)
	preview_box.add_theme_stylebox_override("panel", pb_style)
