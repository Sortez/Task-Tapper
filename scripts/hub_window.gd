extends Window

signal customization_applied(costume_id: String, keyboard_skin_id: String, counter_deco_id: String)
signal size_selected(px: int)
signal always_on_top_toggled(enabled: bool)
signal alternate_hands_toggled(enabled: bool)
signal show_counter_toggled(enabled: bool)
signal auto_gaming_mode_toggled(enabled: bool)
signal manual_gaming_mode_toggled(enabled: bool)
signal check_updates_requested()
signal install_update_requested()
signal quit_requested()
signal task_added(title: String)
signal task_extended(task_id: String)
signal task_solved(task_id: String)
signal task_deleted(task_id: String)
signal test_reminder_requested()

const C_VELVET_BG := Color(0.102, 0.082, 0.137, 1.0)
const C_PLUM_MAIN := Color(0.145, 0.118, 0.200, 1.0)
const C_PLUM_CARD := Color(0.180, 0.145, 0.251, 1.0)
const C_PLUM_DEEP := Color(0.106, 0.082, 0.157, 1.0)
const C_PLUM_SOFT := Color(0.239, 0.192, 0.341, 1.0)
const C_LAVENDER := Color(0.780, 0.651, 1.0, 1.0)
const C_LAVENDER_HOVER := Color(0.847, 0.757, 1.0, 1.0)
const C_KUROMI_PINK := Color(1.0, 0.549, 0.776, 1.0)
const C_TEXT_LIGHT := Color(0.969, 0.941, 1.0, 1.0)
const C_TEXT_MUTED := Color(0.741, 0.682, 0.831, 1.0)
const C_TEXT_DARK := Color(0.102, 0.075, 0.149, 1.0)
const C_BORDER := Color(0.275, 0.220, 0.376, 1.0)
const C_MINT := Color(0.616, 0.878, 0.722, 1.0)
const C_ROSE_QUIT := Color(0.878, 0.424, 0.533, 1.0)

@onready var outer_frame: PanelContainer = $OuterFrame
@onready var brand_label: Label = $OuterFrame/Layout/Sidebar/BrandLabel
@onready var status_label: Label = $OuterFrame/Layout/Sidebar/StatusLabel
@onready var custom_nav_btn: Button = $OuterFrame/Layout/Sidebar/CustomNavBtn
@onready var tasks_nav_btn: Button = $OuterFrame/Layout/Sidebar/TasksNavBtn
@onready var settings_nav_btn: Button = $OuterFrame/Layout/Sidebar/SettingsNavBtn
@onready var hide_btn: Button = $OuterFrame/Layout/Sidebar/HideBtn

@onready var main_card: PanelContainer = $OuterFrame/Layout/MainCard
@onready var custom_page: VBoxContainer = $OuterFrame/Layout/MainCard/ContentArea/CustomPage
@onready var preview_circle: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/PreviewCircle
@onready var preview_keyboard: TextureRect = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/PreviewCircle/PreviewRig/PreviewKeyboard
@onready var preview_sprite: TextureRect = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/PreviewCircle/PreviewRig/PreviewSprite
@onready var setup_title: Label = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/SetupInfoCol/SetupTitle
@onready var setup_details: Label = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/SetupInfoCol/SetupDetails
@onready var apply_custom_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/SetupInfoCol/PreviewActionRow/ApplyCustomBtn
@onready var revert_custom_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/SetupInfoCol/PreviewActionRow/RevertCustomBtn
@onready var test_tap_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/TopSetupRow/SetupInfoCol/PreviewActionRow/TestTapBtn
@onready var category_pill_bg: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/CategoryPillBg
@onready var cat_costume_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/CategoryPillBg/CategoryBar/CatCostumeBtn
@onready var cat_keyboard_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/CategoryPillBg/CategoryBar/CatKeyboardBtn
@onready var cat_counter_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/CategoryPillBg/CategoryBar/CatCounterBtn
@onready var counter_auto_section: VBoxContainer = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/CategoryScroll/CategoryContent/CounterAutoSection
@onready var category_grid: GridContainer = $OuterFrame/Layout/MainCard/ContentArea/CustomPage/CategoryScroll/CategoryContent/CategoryGrid

@onready var tasks_page: VBoxContainer = $OuterFrame/Layout/MainCard/ContentArea/TasksPage
@onready var tasks_header_card: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/TasksHeaderCard
@onready var tasks_title: Label = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/TasksHeaderCard/TasksHeaderVBox/TasksTitle
@onready var tasks_rule: Label = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/TasksHeaderCard/TasksHeaderVBox/TasksRule
@onready var task_input: LineEdit = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/AddTaskRow/TaskInput
@onready var add_task_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/AddTaskRow/AddTaskBtn
@onready var tasks_status_label: Label = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/TasksStatusRow/TasksStatusLabel
@onready var test_reminder_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/TasksStatusRow/TestReminderBtn
@onready var tasks_list: VBoxContainer = $OuterFrame/Layout/MainCard/ContentArea/TasksPage/TasksScroll/TasksList

@onready var settings_page: VBoxContainer = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage
@onready var size_card: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/SizeCard
@onready var size_title: Label = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeTitle
@onready var size_small_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeRow/SizeSmallBtn
@onready var size_med_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeRow/SizeMedBtn
@onready var size_large_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/SizeCard/SizeVBox/SizeRow/SizeLargeBtn
@onready var behavior_card: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard
@onready var behavior_title: Label = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/BehaviorTitle
@onready var always_on_top_check: CheckBox = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/AlwaysOnTopCheck
@onready var alt_hands_check: CheckBox = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/AltHandsCheck
@onready var show_counter_check: CheckBox = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/ShowCounterCheck
@onready var auto_gaming_check: CheckBox = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/AutoGamingCheck
@onready var manual_gaming_check: CheckBox = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/BehaviorCard/BehaviorVBox/ManualGamingCheck
@onready var update_card: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/UpdateCard
@onready var update_title: Label = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/UpdateCard/UpdateVBox/UpdateTitle
@onready var update_status_label: Label = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/UpdateCard/UpdateVBox/UpdateStatusLabel
@onready var check_update_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/UpdateCard/UpdateVBox/UpdateRow/CheckUpdateBtn
@onready var install_update_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/UpdateCard/UpdateVBox/UpdateRow/InstallUpdateBtn
@onready var actions_card: PanelContainer = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/ActionsCard
@onready var quit_btn: Button = $OuterFrame/Layout/MainCard/ContentArea/SettingsPage/ActionsCard/ActionsRow/QuitBtn

var _active_page: String = "customization"
var _active_category: String = "costume"
var _state_snapshot: Dictionary = {}
var _preview_toggle: bool = false
var _preview_reset_timer: float = 0.0
var _syncing_ui: bool = false
var _last_card_key: String = ""
var _rendered_task_signature: String = ""
var _task_time_labels: Dictionary = {}
var _equipped_costume: String = "classic"
var _equipped_keyboard_skin: String = "match_costume"
var _equipped_counter_deco: String = "match_costume"
var _draft_costume: String = "classic"
var _draft_keyboard_skin: String = "match_costume"
var _draft_counter_deco: String = "match_costume"
var _has_loaded_state: bool = false


func _ready() -> void:
	close_requested.connect(hide)
	hide_btn.pressed.connect(hide)
	_apply_cozy_theme()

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
	auto_gaming_check.toggled.connect(func(v: bool):
		if not _syncing_ui:
			auto_gaming_mode_toggled.emit(v)
	)
	manual_gaming_check.toggled.connect(func(v: bool):
		if not _syncing_ui:
			manual_gaming_mode_toggled.emit(v)
	)
	check_update_btn.pressed.connect(func(): check_updates_requested.emit())
	install_update_btn.pressed.connect(func(): install_update_requested.emit())
	quit_btn.pressed.connect(func(): quit_requested.emit())

	apply_custom_btn.pressed.connect(func():
		customization_applied.emit(_draft_costume, _draft_keyboard_skin, _draft_counter_deco)
	)
	revert_custom_btn.pressed.connect(reset_draft_to_equipped)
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

	_equipped_costume = str(snap.get("costume", "classic"))
	_equipped_keyboard_skin = str(snap.get("keyboard_skin", "match_costume"))
	_equipped_counter_deco = str(snap.get("counter_deco", "match_costume"))
	if not _has_loaded_state or bool(snap.get("reset_draft", false)):
		_has_loaded_state = true
		_draft_costume = _equipped_costume
		_draft_keyboard_skin = _equipped_keyboard_skin
		_draft_counter_deco = _equipped_counter_deco

	_update_summary_labels(tap_count, paused, solved)
	_update_apply_controls()
	tasks_nav_btn.text = "  Tasks (%d)" % tasks.size()

	size_small_btn.button_pressed = (win_size == 192)
	size_med_btn.button_pressed = (win_size == 256)
	size_large_btn.button_pressed = (win_size == 384)
	always_on_top_check.button_pressed = snap.get("always_on_top", true)
	alt_hands_check.button_pressed = snap.get("alternate_hands", true)
	show_counter_check.button_pressed = snap.get("show_counter", true)
	auto_gaming_check.button_pressed = snap.get("auto_gaming_mode", true)
	manual_gaming_check.button_pressed = snap.get("manual_gaming_mode", false)

	_refresh_preview_keyboard()
	_refresh_preview_sprite("idle")
	_sync_category_cards(false)
	update_tasks_view(snap)
	if snap.has("updater") and snap["updater"] is Dictionary:
		update_updater_state(snap["updater"])
	_syncing_ui = false


func update_updater_state(u_state: Dictionary) -> void:
	if u_state.is_empty():
		return
	var st: String = str(u_state.get("status", "idle"))
	var msg: String = str(u_state.get("message", "Current version: v%s" % TaskTapperData.APP_VERSION))
	var latest: String = str(u_state.get("latest_version", ""))

	update_status_label.text = msg
	if st == "update_available":
		update_status_label.add_theme_color_override("font_color", C_KUROMI_PINK)
		settings_nav_btn.text = "  Settings  •  Update!"
		install_update_btn.visible = true
		install_update_btn.disabled = false
		install_update_btn.text = "Update to v%s" % latest
		check_update_btn.disabled = false
		check_update_btn.text = "Re-check"
	elif st == "downloading":
		update_status_label.add_theme_color_override("font_color", C_LAVENDER)
		settings_nav_btn.text = "  Settings"
		install_update_btn.visible = true
		install_update_btn.disabled = true
		install_update_btn.text = "Downloading..."
		check_update_btn.disabled = true
	elif st == "installing":
		update_status_label.add_theme_color_override("font_color", C_MINT)
		install_update_btn.visible = true
		install_update_btn.disabled = true
		install_update_btn.text = "Restarting..."
		check_update_btn.disabled = true
	elif st == "checking":
		update_status_label.add_theme_color_override("font_color", C_TEXT_MUTED)
		check_update_btn.disabled = true
		check_update_btn.text = "Checking..."
	elif st == "up_to_date":
		update_status_label.add_theme_color_override("font_color", C_MINT)
		settings_nav_btn.text = "  Settings"
		install_update_btn.visible = false
		check_update_btn.disabled = false
		check_update_btn.text = "Check for Updates"
	elif st == "error":
		update_status_label.add_theme_color_override("font_color", Color(1.0, 0.737, 0.459))
		install_update_btn.visible = false
		check_update_btn.disabled = false
		check_update_btn.text = "Retry Check"
	else:
		update_status_label.add_theme_color_override("font_color", C_TEXT_MUTED)
		settings_nav_btn.text = "  Settings"
		install_update_btn.visible = false
		check_update_btn.disabled = false
		check_update_btn.text = "Check for Updates"


func reset_draft_to_equipped() -> void:
	_draft_costume = _equipped_costume
	_draft_keyboard_skin = _equipped_keyboard_skin
	_draft_counter_deco = _equipped_counter_deco
	_refresh_preview_keyboard()
	_refresh_preview_sprite("idle")
	_update_summary_labels(
		int(_state_snapshot.get("tap_count", 0)),
		bool(_state_snapshot.get("counting_paused", false)),
		int(_state_snapshot.get("solved_tasks", 0))
	)
	_update_apply_controls()
	_sync_category_cards(false)


func update_live_counters(tap_count: int, paused: bool, solved: int) -> void:
	_state_snapshot["tap_count"] = tap_count
	_state_snapshot["counting_paused"] = paused
	_state_snapshot["solved_tasks"] = solved
	_update_summary_labels(tap_count, paused, solved)
	_sync_category_cards(false)


func _update_summary_labels(tap_count: int, paused: bool, solved: int) -> void:
	var has_changes: bool = (_draft_costume != _equipped_costume) or (_draft_keyboard_skin != _equipped_keyboard_skin) or (_draft_counter_deco != _equipped_counter_deco)

	if paused:
		status_label.text = "⏸ Paused for task\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", Color(1.0, 0.737, 0.459))
	else:
		status_label.text = "● Counting active\n%s taps" % TaskTapperData.format_count(tap_count)
		status_label.add_theme_color_override("font_color", C_MINT)

	var c_info: Dictionary = TaskTapperData.COSTUMES.get(_draft_costume, TaskTapperData.COSTUMES["classic"])
	var c_label: String = c_info["label"]
	var d_label: String = ""
	if _draft_counter_deco == "match_costume":
		var matched_id: String = str(c_info.get("default_deco", "kuromi_pink"))
		var matched_label: String = TaskTapperData.COUNTER_DECORATIONS.get(matched_id, TaskTapperData.COUNTER_DECORATIONS["kuromi_pink"])["label"]
		d_label = "Match Costume (%s)" % matched_label
	else:
		d_label = TaskTapperData.COUNTER_DECORATIONS.get(_draft_counter_deco, TaskTapperData.COUNTER_DECORATIONS["kuromi_pink"])["label"]
	var k_label: String = ""
	if _draft_keyboard_skin == "match_costume":
		var matched_kb_id: String = str(c_info.get("default_keyboard", "default"))
		var matched_kb_label: String = TaskTapperData.KEYBOARD_SKINS.get(matched_kb_id, TaskTapperData.KEYBOARD_SKINS["default"])["label"]
		k_label = "Match Costume (%s)" % matched_kb_label
	else:
		k_label = TaskTapperData.KEYBOARD_SKINS.get(_draft_keyboard_skin, TaskTapperData.KEYBOARD_SKINS["default"])["label"]
	var suffix: String = "  (unsaved preview)" if has_changes else ""
	setup_details.text = "Costume: %s%s\nKeyboard: %s\nCounter Style: %s\nTotal Taps: %s   •   Tasks Solved: %d" % [
		c_label, suffix, k_label, d_label, TaskTapperData.format_count(tap_count), solved
	]


func _update_apply_controls() -> void:
	var has_changes: bool = (_draft_costume != _equipped_costume) or (_draft_keyboard_skin != _equipped_keyboard_skin) or (_draft_counter_deco != _equipped_counter_deco)
	apply_custom_btn.disabled = not has_changes
	revert_custom_btn.visible = has_changes
	if has_changes:
		apply_custom_btn.text = "Apply Customization"
		_style_cozy_pill_button(apply_custom_btn, C_KUROMI_PINK, Color(1.0, 0.67, 0.84), C_TEXT_DARK, 14)
	else:
		apply_custom_btn.text = "Equipped ✓"
		_style_cozy_pill_button(apply_custom_btn, C_PLUM_SOFT, C_PLUM_SOFT, C_TEXT_MUTED, 14)


func _select_draft_costume(cid: String) -> void:
	var tap_count: int = int(_state_snapshot.get("tap_count", 0))
	if not TaskTapperData.COSTUMES.has(cid) or not TaskTapperData.is_costume_unlocked(cid, tap_count) or _draft_costume == cid:
		return
	_draft_costume = cid
	_refresh_preview_keyboard()
	_refresh_preview_sprite("idle")
	_update_summary_labels(
		int(_state_snapshot.get("tap_count", 0)),
		bool(_state_snapshot.get("counting_paused", false)),
		int(_state_snapshot.get("solved_tasks", 0))
	)
	_update_apply_controls()
	_sync_category_cards(false)


func _select_draft_keyboard_skin(kid: String) -> void:
	var tap_count: int = int(_state_snapshot.get("tap_count", 0))
	if not TaskTapperData.KEYBOARD_SKINS.has(kid) or not TaskTapperData.is_keyboard_unlocked(kid, tap_count) or _draft_keyboard_skin == kid:
		return
	_draft_keyboard_skin = kid
	_refresh_preview_keyboard()
	_update_summary_labels(
		int(_state_snapshot.get("tap_count", 0)),
		bool(_state_snapshot.get("counting_paused", false)),
		int(_state_snapshot.get("solved_tasks", 0))
	)
	_update_apply_controls()
	_sync_category_cards(false)


func _select_draft_counter_deco(did: String) -> void:
	if not TaskTapperData.COUNTER_DECORATIONS.has(did) or _draft_counter_deco == did:
		return
	_draft_counter_deco = did
	_update_summary_labels(
		int(_state_snapshot.get("tap_count", 0)),
		bool(_state_snapshot.get("counting_paused", false)),
		int(_state_snapshot.get("solved_tasks", 0))
	)
	_update_apply_controls()
	_sync_category_cards(false)


func update_task_timers_only(snap: Dictionary) -> void:
	update_tasks_view(snap)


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
		tasks_status_label.add_theme_color_override("font_color", Color(1.0, 0.737, 0.459))
	elif tasks.is_empty():
		tasks_status_label.text = "No tasks listed — Kuromi asks what's next in %s (counting active • Solved: %d)" % [
			TaskTapperData.format_duration(idle_sec), solved
		]
		tasks_status_label.add_theme_color_override("font_color", Color(0.812, 0.761, 0.902))
	else:
		var soonest: float = 3600.0
		for t in tasks:
			soonest = minf(soonest, float(t.get("remaining_sec", 3600.0)))
		tasks_status_label.text = "Next task check-in in %s (Solved: %d)" % [
			TaskTapperData.format_duration(soonest), solved
		]
		tasks_status_label.add_theme_color_override("font_color", C_MINT)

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
						sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.737, 0.459))
					else:
						sub_lbl.text = "Check-in in %s" % TaskTapperData.format_duration(rem)
						sub_lbl.add_theme_color_override("font_color", C_TEXT_MUTED)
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
		lbl.add_theme_color_override("font_color", C_TEXT_MUTED)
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
		title_lbl.add_theme_color_override("font_color", C_TEXT_LIGHT)
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.add_theme_font_size_override("font_size", 12)
		if is_due:
			sub_lbl.text = "Check-in due! Extend or Solve to resume counting."
			sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.737, 0.459))
		else:
			sub_lbl.text = "Check-in in %s" % TaskTapperData.format_duration(rem)
			sub_lbl.add_theme_color_override("font_color", C_TEXT_MUTED)
		info.add_child(sub_lbl)
		_task_time_labels[tid] = sub_lbl

		var ext_btn := Button.new()
		ext_btn.text = "Extend +1h"
		_style_cozy_pill_button(ext_btn, C_LAVENDER, C_LAVENDER_HOVER, C_TEXT_DARK)
		ext_btn.pressed.connect(func(): task_extended.emit(tid))
		row.add_child(ext_btn)

		var solve_btn := Button.new()
		solve_btn.text = "Solve ✓"
		_style_cozy_pill_button(solve_btn, C_MINT, Color(0.71, 0.92, 0.79), Color(0.086, 0.165, 0.122))
		solve_btn.pressed.connect(func(): task_solved.emit(tid))
		row.add_child(solve_btn)

		var del_btn := Button.new()
		del_btn.text = "✕"
		_style_cozy_pill_button(del_btn, C_PLUM_SOFT, Color(0.31, 0.25, 0.43), C_TEXT_LIGHT)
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
	var unlocked_count: int = TaskTapperData.count_unlocked_skins(int(_state_snapshot.get("tap_count", 0)))
	var key := "%s|%s|%s|%s|%d" % [_active_category, _draft_costume, _draft_keyboard_skin, _draft_counter_deco, unlocked_count]
	if not force and key == _last_card_key:
		return
	_last_card_key = key
	_rebuild_category_cards()


func _rebuild_category_cards() -> void:
	for child in counter_auto_section.get_children():
		child.queue_free()
	for child in category_grid.get_children():
		child.queue_free()

	counter_auto_section.visible = (_active_category == "counter" or _active_category == "keyboard")

	var active_costume: String = _draft_costume
	var active_deco: String = _draft_counter_deco
	var tap_count: int = int(_state_snapshot.get("tap_count", 0))
	category_grid.columns = 3

	if _active_category == "costume":
		for cid in TaskTapperData.COSTUME_ORDER:
			var info: Dictionary = TaskTapperData.COSTUMES[cid]
			var req_taps: int = TaskTapperData.get_costume_unlock_taps(str(cid))
			var unlocked: bool = tap_count >= req_taps
			var is_active: bool = unlocked and (str(cid) == active_costume)
			var card_title: String = info["label"] if unlocked else "???"
			var card_tint: Color = C_PLUM_SOFT if unlocked else C_PLUM_DEEP
			var card_btn := _make_square_item_card(card_title, is_active, card_tint)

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
			thumb.offset_bottom = -6
			thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not unlocked:
				thumb.modulate = Color(0.02, 0.015, 0.04, 1.0)
			card_btn.get_node("InnerBg").add_child(thumb)

			if unlocked:
				card_btn.pressed.connect(func(): _select_draft_costume(str(cid)))
			else:
				card_btn.disabled = true
				card_btn.tooltip_text = "Unlock at %s taps (%s / %s)" % [
					TaskTapperData.format_count(req_taps),
					TaskTapperData.format_count(tap_count),
					TaskTapperData.format_count(req_taps),
				]
				card_btn.get_node("InnerBg").add_child(_make_lock_badge(req_taps))
			category_grid.add_child(card_btn)

	elif _active_category == "keyboard":
		var active_kb: String = _draft_keyboard_skin
		var is_auto_kb: bool = (active_kb == "match_costume")
		var kb_banner := _make_auto_match_keyboard_banner(active_costume, is_auto_kb)
		counter_auto_section.add_child(kb_banner)
		counter_auto_section.add_child(_make_section_divider("FIXED KEYBOARDS"))

		for kid in TaskTapperData.KEYBOARD_SKIN_ORDER:
			if str(kid) == "match_costume":
				continue
			var kb: Dictionary = TaskTapperData.KEYBOARD_SKINS[kid]
			var req_taps: int = TaskTapperData.get_keyboard_unlock_taps(str(kid))
			var unlocked: bool = tap_count >= req_taps
			var is_active: bool = unlocked and (str(kid) == active_kb)
			var card_title: String = kb["label"] if unlocked else "???"
			var card_tint: Color = Color(0.208, 0.169, 0.290, 1.0) if unlocked else C_PLUM_DEEP
			var kb_btn := _make_square_item_card(card_title, is_active, card_tint)

			var kb_atlas := AtlasTexture.new()
			kb_atlas.atlas = kb["texture"]
			kb_atlas.region = Rect2(172, 745, 680, 210)
			var kb_thumb := TextureRect.new()
			kb_thumb.texture = kb_atlas
			kb_thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			kb_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			kb_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			kb_thumb.anchor_right = 1.0
			kb_thumb.anchor_bottom = 1.0
			kb_thumb.offset_left = 10
			kb_thumb.offset_top = 10
			kb_thumb.offset_right = -10
			kb_thumb.offset_bottom = -10
			kb_thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not unlocked:
				kb_thumb.modulate = Color(0.02, 0.015, 0.04, 1.0)
			kb_btn.get_node("InnerBg").add_child(kb_thumb)

			if unlocked:
				kb_btn.pressed.connect(func(): _select_draft_keyboard_skin(str(kid)))
			else:
				kb_btn.disabled = true
				kb_btn.tooltip_text = "Unlock at %s taps (%s / %s)" % [
					TaskTapperData.format_count(req_taps),
					TaskTapperData.format_count(tap_count),
					TaskTapperData.format_count(req_taps),
				]
				kb_btn.get_node("InnerBg").add_child(_make_lock_badge(req_taps))
			category_grid.add_child(kb_btn)

	elif _active_category == "counter":
		var is_auto_match: bool = (active_deco == "match_costume")
		var auto_banner := _make_auto_match_banner(active_costume, is_auto_match)
		counter_auto_section.add_child(auto_banner)
		counter_auto_section.add_child(_make_section_divider("FIXED STYLES"))

		for did in TaskTapperData.COUNTER_DECO_ORDER:
			if str(did) == "match_costume":
				continue
			var info: Dictionary = TaskTapperData.COUNTER_DECORATIONS[did]
			var is_active: bool = (str(did) == active_deco)
			var card_btn := _make_square_item_card(info["label"], is_active, Color(0.227, 0.180, 0.329, 1.0))

			var center := CenterContainer.new()
			center.anchor_right = 1.0
			center.anchor_bottom = 1.0
			center.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_btn.get_node("InnerBg").add_child(center)

			var sample_badge := PanelContainer.new()
			sample_badge.custom_minimum_size = Vector2(68, 34)
			sample_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sample_lbl := Label.new()
			sample_lbl.text = "123"
			sample_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sample_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			sample_badge.add_child(sample_lbl)
			TaskTapperData.apply_counter_badge_style(sample_badge, sample_lbl, active_costume, str(did), 256, false)
			center.add_child(sample_badge)

			card_btn.pressed.connect(func(): _select_draft_counter_deco(str(did)))
			category_grid.add_child(card_btn)


func _make_lock_badge(required_taps: int) -> CenterContainer:
	var holder := CenterContainer.new()
	holder.anchor_right = 1.0
	holder.anchor_bottom = 1.0
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.082, 0.063, 0.122, 0.88)
	ps.border_color = C_BORDER
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(10)
	ps.content_margin_left = 8
	ps.content_margin_right = 8
	ps.content_margin_top = 3
	ps.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", ps)

	var lbl := Label.new()
	lbl.text = "🔒 %s taps" % TaskTapperData.format_count(required_taps)
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", C_LAVENDER)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lbl)

	holder.add_child(pill)
	return holder


func _make_section_divider(title: String) -> HBoxContainer:
	var sep_row := HBoxContainer.new()
	sep_row.add_theme_constant_override("separation", 10)
	var sep_lbl := Label.new()
	sep_lbl.text = title
	sep_lbl.add_theme_font_size_override("font_size", 11)
	sep_lbl.add_theme_color_override("font_color", C_TEXT_MUTED)
	sep_row.add_child(sep_lbl)
	var sep_line := HSeparator.new()
	sep_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep_line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var line_style := StyleBoxLine.new()
	line_style.color = C_BORDER
	line_style.thickness = 1
	sep_line.add_theme_stylebox_override("separator", line_style)
	sep_row.add_child(sep_line)
	return sep_row


func _make_auto_match_keyboard_banner(active_costume: String, is_active: bool) -> Button:
	var c_info: Dictionary = TaskTapperData.COSTUMES.get(active_costume, TaskTapperData.COSTUMES["classic"])
	var c_label: String = str(c_info.get("label", "Classic Kuromi"))
	var matched_kb: Dictionary = TaskTapperData.resolve_keyboard_skin(active_costume, "match_costume")
	var matched_label: String = str(matched_kb.get("label", "Classic Black & Pink"))

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 72)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_contents = true

	var normal := StyleBoxFlat.new()
	normal.bg_color = C_PLUM_CARD
	normal.border_color = C_KUROMI_PINK if is_active else C_BORDER
	normal.set_border_width_all(3 if is_active else 1)
	normal.set_corner_radius_all(14)
	if is_active:
		normal.shadow_color = Color(1.0, 0.549, 0.776, 0.35)
		normal.shadow_size = 6

	var hover := normal.duplicate()
	hover.bg_color = Color(0.220, 0.176, 0.306, 1.0)
	hover.border_color = C_KUROMI_PINK if is_active else C_LAVENDER

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", normal)

	var margin := MarginContainer.new()
	margin.anchor_right = 1.0
	margin.anchor_bottom = 1.0
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var kb_atlas := AtlasTexture.new()
	kb_atlas.atlas = matched_kb["texture"]
	kb_atlas.region = Rect2(172, 745, 680, 210)
	var kb_thumb := TextureRect.new()
	kb_thumb.texture = kb_atlas
	kb_thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kb_thumb.custom_minimum_size = Vector2(76, 36)
	kb_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kb_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kb_thumb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kb_thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(kb_thumb)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_col.add_theme_constant_override("separation", 2)
	info_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info_col)

	var title_lbl := Label.new()
	title_lbl.text = "Auto-Match Active Costume"
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", C_TEXT_LIGHT)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_col.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "Automatically follows your outfit — currently %s (%s)" % [matched_label, c_label]
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", C_TEXT_MUTED)
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_col.add_child(sub_lbl)

	var status_pill := PanelContainer.new()
	status_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = C_KUROMI_PINK if is_active else C_PLUM_SOFT
	pill_style.set_corner_radius_all(12)
	pill_style.content_margin_left = 12
	pill_style.content_margin_right = 12
	pill_style.content_margin_top = 5
	pill_style.content_margin_bottom = 5
	status_pill.add_theme_stylebox_override("panel", pill_style)
	var pill_lbl := Label.new()
	pill_lbl.text = "Active ✓" if is_active else "Use Auto"
	pill_lbl.add_theme_font_size_override("font_size", 12)
	pill_lbl.add_theme_color_override("font_color", C_TEXT_DARK if is_active else C_TEXT_LIGHT)
	pill_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_pill.add_child(pill_lbl)
	row.add_child(status_pill)

	btn.pressed.connect(func(): _select_draft_keyboard_skin("match_costume"))
	return btn


func _make_auto_match_banner(active_costume: String, is_active: bool) -> Button:
	var c_info: Dictionary = TaskTapperData.COSTUMES.get(active_costume, TaskTapperData.COSTUMES["classic"])
	var c_label: String = str(c_info.get("label", "Classic Kuromi"))
	var matched_id: String = str(c_info.get("default_deco", "kuromi_pink"))
	var matched_label: String = str(TaskTapperData.COUNTER_DECORATIONS.get(matched_id, TaskTapperData.COUNTER_DECORATIONS["kuromi_pink"]).get("label", "Kuromi Pink"))

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 72)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_contents = true

	var normal := StyleBoxFlat.new()
	normal.bg_color = C_PLUM_CARD
	normal.border_color = C_KUROMI_PINK if is_active else C_BORDER
	normal.set_border_width_all(3 if is_active else 1)
	normal.set_corner_radius_all(14)
	if is_active:
		normal.shadow_color = Color(1.0, 0.549, 0.776, 0.35)
		normal.shadow_size = 6

	var hover := normal.duplicate()
	hover.bg_color = Color(0.220, 0.176, 0.306, 1.0)
	hover.border_color = C_KUROMI_PINK if is_active else C_LAVENDER

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", normal)

	var margin := MarginContainer.new()
	margin.anchor_right = 1.0
	margin.anchor_bottom = 1.0
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var preview_holder := CenterContainer.new()
	preview_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(preview_holder)

	var sample_badge := PanelContainer.new()
	sample_badge.custom_minimum_size = Vector2(68, 34)
	sample_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sample_lbl := Label.new()
	sample_lbl.text = "123"
	sample_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sample_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sample_badge.add_child(sample_lbl)
	TaskTapperData.apply_counter_badge_style(sample_badge, sample_lbl, active_costume, "match_costume", 256, false)
	preview_holder.add_child(sample_badge)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_col.add_theme_constant_override("separation", 2)
	info_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info_col)

	var title_lbl := Label.new()
	title_lbl.text = "Auto-Match Active Costume"
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", C_TEXT_LIGHT)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_col.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "Automatically follows your outfit — currently %s (%s)" % [matched_label, c_label]
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", C_TEXT_MUTED)
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_col.add_child(sub_lbl)

	var status_pill := PanelContainer.new()
	status_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = C_KUROMI_PINK if is_active else C_PLUM_SOFT
	pill_style.set_corner_radius_all(12)
	pill_style.content_margin_left = 12
	pill_style.content_margin_right = 12
	pill_style.content_margin_top = 5
	pill_style.content_margin_bottom = 5
	status_pill.add_theme_stylebox_override("panel", pill_style)
	var pill_lbl := Label.new()
	pill_lbl.text = "Active ✓" if is_active else "Use Auto"
	pill_lbl.add_theme_font_size_override("font_size", 12)
	pill_lbl.add_theme_color_override("font_color", C_TEXT_DARK if is_active else C_TEXT_LIGHT)
	pill_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_pill.add_child(pill_lbl)
	row.add_child(status_pill)

	btn.pressed.connect(func(): _select_draft_counter_deco("match_costume"))
	return btn


func _make_square_item_card(item_name: String, highlighted: bool, inner_tint: Color) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(160, 146)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_contents = true

	var normal := StyleBoxFlat.new()
	normal.bg_color = C_PLUM_CARD
	normal.border_color = C_KUROMI_PINK if highlighted else C_BORDER
	normal.set_border_width_all(3 if highlighted else 1)
	normal.set_corner_radius_all(14)
	if highlighted:
		normal.shadow_color = Color(1.0, 0.549, 0.776, 0.40)
		normal.shadow_size = 6

	var hover := normal.duplicate()
	hover.bg_color = Color(0.220, 0.176, 0.306, 1.0)
	hover.border_color = C_KUROMI_PINK if highlighted else C_LAVENDER

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_stylebox_override("disabled", normal)

	var inner := Panel.new()
	inner.name = "InnerBg"
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_s := StyleBoxFlat.new()
	inner_s.bg_color = inner_tint
	inner_s.set_corner_radius_all(10)
	inner.add_theme_stylebox_override("panel", inner_s)
	inner.anchor_right = 1.0
	inner.anchor_bottom = 1.0
	inner.offset_left = 10
	inner.offset_top = 10
	inner.offset_right = -10
	inner.offset_bottom = -34
	btn.add_child(inner)

	var lbl := Label.new()
	lbl.text = item_name
	lbl.anchor_top = 1.0
	lbl.anchor_bottom = 1.0
	lbl.anchor_right = 1.0
	lbl.offset_left = 8
	lbl.offset_top = -30
	lbl.offset_right = -8
	lbl.offset_bottom = -4
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", C_TEXT_LIGHT)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(lbl)

	return btn


func _trigger_preview_tap() -> void:
	_preview_toggle = not _preview_toggle
	_refresh_preview_sprite("right" if _preview_toggle else "left")
	_preview_reset_timer = 0.14


func _refresh_preview_keyboard() -> void:
	var kb_data: Dictionary = TaskTapperData.resolve_keyboard_skin(_draft_costume, _draft_keyboard_skin)
	preview_keyboard.texture = kb_data["texture"]


func _refresh_preview_sprite(pose_key: String) -> void:
	var set_data: Dictionary = TaskTapperData.COSTUMES.get(_draft_costume, TaskTapperData.COSTUMES["classic"])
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
	s.bg_color = C_PLUM_CARD
	s.border_color = C_KUROMI_PINK if highlighted else C_BORDER
	s.set_border_width_all(2 if highlighted else 1)
	s.set_corner_radius_all(12)
	s.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", s)
	return card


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
	hover.bg_color = Color(0.780, 0.651, 1.0, 0.16)
	hover.set_corner_radius_all(18)
	var active := StyleBoxFlat.new()
	active.bg_color = C_LAVENDER
	active.set_corner_radius_all(18)
	active.shadow_color = Color(0, 0, 0, 0.25)
	active.shadow_size = 4
	active.shadow_offset = Vector2(0, 2)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", active)
	btn.add_theme_stylebox_override("hover_pressed", active)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_color_override("font_color", C_TEXT_LIGHT)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", C_TEXT_DARK)
	btn.add_theme_color_override("font_hover_pressed_color", C_TEXT_DARK)
	btn.add_theme_font_size_override("font_size", 14)


func _style_category_tab(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.set_corner_radius_all(14)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.780, 0.651, 1.0, 0.16)
	hover.set_corner_radius_all(14)
	var active := StyleBoxFlat.new()
	active.bg_color = C_LAVENDER
	active.set_corner_radius_all(14)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", active)
	btn.add_theme_stylebox_override("hover_pressed", active)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_color_override("font_color", C_TEXT_MUTED)
	btn.add_theme_color_override("font_hover_color", C_TEXT_LIGHT)
	btn.add_theme_color_override("font_pressed_color", C_TEXT_DARK)
	btn.add_theme_color_override("font_hover_pressed_color", C_TEXT_DARK)
	btn.add_theme_font_size_override("font_size", 13)


func _apply_cozy_theme() -> void:
	var frame_s := StyleBoxFlat.new()
	frame_s.bg_color = C_VELVET_BG
	frame_s.set_content_margin_all(14)
	outer_frame.add_theme_stylebox_override("panel", frame_s)

	var card_s := StyleBoxFlat.new()
	card_s.bg_color = C_PLUM_MAIN
	card_s.border_color = C_BORDER
	card_s.set_border_width_all(1)
	card_s.set_corner_radius_all(18)
	card_s.set_content_margin_all(18)
	main_card.add_theme_stylebox_override("panel", card_s)

	brand_label.add_theme_color_override("font_color", Color(0.918, 0.851, 1.0))
	brand_label.add_theme_color_override("font_outline_color", Color(0.071, 0.051, 0.106))
	brand_label.add_theme_constant_override("outline_size", 4)

	setup_title.add_theme_color_override("font_color", C_TEXT_LIGHT)
	setup_details.add_theme_color_override("font_color", C_TEXT_MUTED)

	var circle_s := StyleBoxFlat.new()
	circle_s.bg_color = C_PLUM_CARD
	circle_s.border_color = Color(0.369, 0.290, 0.518)
	circle_s.set_border_width_all(2)
	circle_s.set_corner_radius_all(78)
	circle_s.set_content_margin_all(8)
	preview_circle.add_theme_stylebox_override("panel", circle_s)

	var pill_bg := StyleBoxFlat.new()
	pill_bg.bg_color = C_PLUM_DEEP
	pill_bg.set_corner_radius_all(16)
	pill_bg.set_content_margin_all(4)
	category_pill_bg.add_theme_stylebox_override("panel", pill_bg)

	for nav in [custom_nav_btn, tasks_nav_btn, settings_nav_btn, hide_btn]:
		_style_sidebar_nav(nav)

	for tab in [cat_costume_btn, cat_keyboard_btn, cat_counter_btn]:
		_style_category_tab(tab)

	_style_cozy_pill_button(apply_custom_btn, C_PLUM_SOFT, C_PLUM_SOFT, C_TEXT_MUTED, 14)
	_style_cozy_pill_button(revert_custom_btn, C_PLUM_SOFT, Color(0.31, 0.25, 0.43), C_TEXT_LIGHT, 14)
	_style_cozy_pill_button(test_tap_btn, C_PLUM_SOFT, C_LAVENDER, C_TEXT_LIGHT, 14)
	_style_cozy_pill_button(add_task_btn, C_LAVENDER, C_LAVENDER_HOVER, C_TEXT_DARK, 12)
	_style_cozy_pill_button(test_reminder_btn, C_PLUM_SOFT, Color(0.31, 0.25, 0.43), C_TEXT_LIGHT, 12)

	var header_s := StyleBoxFlat.new()
	header_s.bg_color = C_PLUM_DEEP
	header_s.border_color = C_BORDER
	header_s.set_border_width_all(1)
	header_s.set_corner_radius_all(14)
	header_s.set_content_margin_all(12)
	tasks_header_card.add_theme_stylebox_override("panel", header_s)
	tasks_title.add_theme_color_override("font_color", C_TEXT_LIGHT)
	tasks_rule.add_theme_color_override("font_color", C_TEXT_MUTED)

	var input_s := StyleBoxFlat.new()
	input_s.bg_color = C_PLUM_DEEP
	input_s.border_color = Color(0.341, 0.271, 0.471)
	input_s.set_border_width_all(2)
	input_s.set_corner_radius_all(12)
	input_s.content_margin_left = 10
	input_s.content_margin_right = 10
	task_input.add_theme_stylebox_override("normal", input_s)
	task_input.add_theme_stylebox_override("focus", input_s)
	task_input.add_theme_color_override("font_color", C_TEXT_LIGHT)
	task_input.add_theme_color_override("font_placeholder_color", Color(0.584, 0.518, 0.690))
	task_input.add_theme_color_override("caret_color", C_KUROMI_PINK)

	for scard in [size_card, behavior_card, update_card, actions_card]:
		var cs := StyleBoxFlat.new()
		cs.bg_color = C_PLUM_CARD
		cs.border_color = C_BORDER
		cs.set_border_width_all(1)
		cs.set_corner_radius_all(14)
		cs.set_content_margin_all(14)
		scard.add_theme_stylebox_override("panel", cs)

	size_title.add_theme_color_override("font_color", C_TEXT_LIGHT)
	behavior_title.add_theme_color_override("font_color", C_TEXT_LIGHT)
	update_title.add_theme_color_override("font_color", C_TEXT_LIGHT)
	update_status_label.add_theme_color_override("font_color", C_TEXT_MUTED)

	for sbtn in [size_small_btn, size_med_btn, size_large_btn]:
		var sn := StyleBoxFlat.new()
		sn.bg_color = C_PLUM_SOFT
		sn.set_corner_radius_all(12)
		var sa := sn.duplicate()
		sa.bg_color = C_LAVENDER
		sbtn.add_theme_stylebox_override("normal", sn)
		sbtn.add_theme_stylebox_override("hover", sa)
		sbtn.add_theme_stylebox_override("pressed", sa)
		sbtn.add_theme_stylebox_override("hover_pressed", sa)
		sbtn.add_theme_color_override("font_color", C_TEXT_LIGHT)
		sbtn.add_theme_color_override("font_hover_color", C_TEXT_DARK)
		sbtn.add_theme_color_override("font_pressed_color", C_TEXT_DARK)
		sbtn.add_theme_color_override("font_hover_pressed_color", C_TEXT_DARK)

	for chk in [always_on_top_check, alt_hands_check, show_counter_check, auto_gaming_check, manual_gaming_check]:
		chk.add_theme_color_override("font_color", C_TEXT_LIGHT)
		chk.add_theme_color_override("font_hover_color", Color.WHITE)
		chk.add_theme_color_override("font_pressed_color", C_TEXT_LIGHT)
		chk.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
		chk.add_theme_color_override("font_focus_color", C_TEXT_LIGHT)

	_style_cozy_pill_button(check_update_btn, C_PLUM_SOFT, Color(0.31, 0.25, 0.43), C_TEXT_LIGHT, 12)
	_style_cozy_pill_button(install_update_btn, C_KUROMI_PINK, Color(1.0, 0.67, 0.84), C_TEXT_DARK, 12)
	_style_cozy_pill_button(quit_btn, C_ROSE_QUIT, Color(0.93, 0.50, 0.60), Color.WHITE, 12)
