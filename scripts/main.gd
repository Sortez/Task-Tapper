extends Control

const SETTINGS_PATH := "user://settings.cfg"
const MIN_SIZE := 128
const MAX_SIZE := 512
const SIZE_STEP := 32
const RELEASE_HOLD_SEC := 0.08

const TASK_REMINDER_SEC := 3600.0
const IDLE_PROMPT_SEC := 1800.0

const KIND_KEYBOARD := 1
const KIND_MOUSE := 2
const KIND_FULLSCREEN := 3

const VK_LSHIFT := 0xA0
const VK_RSHIFT := 0xA1

const MOUSE_LEFT := 1
const MOUSE_RIGHT := 2

const TRAY_CMD_COUNT_HEADER := 0
const TRAY_CMD_OPEN_STUDIO := 1
const TRAY_CMD_OPEN_TASKS := 2
const TRAY_CMD_TOGGLE_VISIBLE := 3
const TRAY_CMD_EXIT := 4
const TRAY_CMD_GAMING_MODE := 5
const TRAY_CMD_UPDATE := 6

const LEFT_KEYBOARD_VKS := {
	0x1B: true, # Esc
	0x09: true, # Tab
	0x14: true, # Caps Lock
	0xA0: true, # LShift
	0xA2: true, # LCtrl
	0xA4: true, # LAlt
	0x5B: true, # LWin
	0xC0: true, # `~
	0x31: true, 0x32: true, 0x33: true, 0x34: true, 0x35: true, # 1-5
	0x51: true, 0x57: true, 0x45: true, 0x52: true, 0x54: true, # Q W E R T
	0x41: true, 0x53: true, 0x44: true, 0x46: true, 0x47: true, # A S D F G
	0x5A: true, 0x58: true, 0x43: true, 0x56: true, 0x42: true, # Z X C V B
	0x70: true, 0x71: true, 0x72: true, 0x73: true, 0x74: true, 0x75: true, # F1-F6
}

enum Pose { IDLE, RIGHT_HAND, LEFT_HAND }

@onready var mascot_rig: Control = $MascotRig
@onready var keyboard_sprite: TextureRect = $MascotRig/KeyboardSprite
@onready var sprite: TextureRect = $MascotRig/KuromiSprite
@onready var counter_badge: PanelContainer = $CounterBadge
@onready var counter_label: Label = $CounterBadge/CounterLabel
@onready var tray_menu: PopupMenu = $TrayMenu
@onready var tray_icon: StatusIndicator = $TrayIcon
@onready var hub_window: Window = $HubWindow
@onready var reminder_popup: Window = $ReminderPopup
@onready var updater: TaskTapperUpdater = $Updater

var _udp := PacketPeerUDP.new()
var _hook_pid: int = -1
var _pressed_inputs: Dictionary = {}
var _space_toggle: bool = false
var _release_timer: float = 0.0
var _current_pose: Pose = Pose.IDLE
var _bounce_tween: Tween

var _tap_count: int = 0
var _solved_tasks: int = 0
var _show_counter: bool = true
var _always_on_top: bool = true
var _kuromi_visible: bool = true
var _alternate_hands: bool = true
var _auto_gaming_mode: bool = true
var _manual_gaming_mode: bool = false
var _fullscreen_detected: bool = false
var _costume: String = "classic"
var _keyboard_skin: String = "match_costume"
var _counter_deco: String = "match_costume"
var _window_size: int = 256

var _tasks: Array[Dictionary] = []
var _next_task_seq: int = 1
var _pending_task_id: String = ""
var _counting_paused: bool = false
var _idle_prompt_timer: float = IDLE_PROMPT_SEC
var _hub_tick_accum: float = 0.0

const DRAG_THRESHOLD_PX := 6.0
var _left_pressing: bool = false
var _left_press_pos: Vector2i = Vector2i.ZERO
var _did_drag: bool = false


func _ready() -> void:
	_load_settings()
	_apply_keyboard_texture()
	_apply_current_pose_texture()
	_apply_badge_theme()
	mascot_rig.pivot_offset = size * 0.5

	_update_counter_ui()
	_setup_tray_menu()
	_connect_ui_signals()

	if DisplayServer.get_name() == "headless":
		return

	_configure_window()
	_setup_tray_icon()
	_apply_gaming_mode_state()
	_start_input_hook()

	if _tasks.is_empty():
		call_deferred("_show_startup_idle_prompt")


func _show_startup_idle_prompt() -> void:
	if _tasks.is_empty() and DisplayServer.get_name() != "headless":
		_idle_prompt_timer = IDLE_PROMPT_SEC
		reminder_popup.show_idle_prompt(_costume, _overlay_rect())


func _configure_window() -> void:
	var win := get_window()
	win.borderless = true
	win.transparent = true
	win.transparent_bg = true
	win.always_on_top = _always_on_top
	win.size = Vector2i(_window_size, _window_size)
	_apply_badge_theme()

	var usable := DisplayServer.screen_get_usable_rect()
	var saved_pos := _load_saved_position()
	if saved_pos.x >= 0:
		win.position = saved_pos
	else:
		win.position = Vector2i(
			usable.position.x + usable.size.x - _window_size - 24,
			usable.position.y + usable.size.y - _window_size - 8
		)


func _setup_tray_icon() -> void:
	_update_tray_icon()
	tray_icon.tooltip = "Task-Tapper (Kuromi)"
	tray_icon.menu = tray_menu.get_path()
	tray_icon.pressed.connect(_on_tray_pressed)


func _update_tray_icon() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var idle_tex: Texture2D = TaskTapperData.COSTUMES.get(_costume, TaskTapperData.COSTUMES["classic"])["idle"]
	var img := idle_tex.get_image()
	if img != null:
		var head := img.get_region(Rect2i(192, 150, 640, 640))
		head.resize(32, 32, Image.INTERPOLATE_NEAREST)
		tray_icon.icon = ImageTexture.create_from_image(head)


func _setup_tray_menu() -> void:
	tray_menu.clear()
	tray_menu.add_item("Taps: 0", TRAY_CMD_COUNT_HEADER)
	tray_menu.set_item_disabled(0, true)
	tray_menu.add_item("Open Studio", TRAY_CMD_OPEN_STUDIO)
	tray_menu.add_item("Open Tasks", TRAY_CMD_OPEN_TASKS)
	tray_menu.add_separator()
	tray_menu.add_check_item("Show Kuromi", TRAY_CMD_TOGGLE_VISIBLE)
	tray_menu.add_check_item("Gaming Mode (Click-Through)", TRAY_CMD_GAMING_MODE)
	tray_menu.add_item("Check for Updates", TRAY_CMD_UPDATE)
	tray_menu.add_item("Exit", TRAY_CMD_EXIT)
	tray_menu.id_pressed.connect(_on_tray_menu_id_pressed)
	_sync_tray_menu()


func _sync_tray_menu() -> void:
	var suffix := " (Paused)" if _counting_paused else ""
	tray_menu.set_item_text(
		tray_menu.get_item_index(TRAY_CMD_COUNT_HEADER),
		"Taps: %s%s" % [TaskTapperData.format_count(_tap_count), suffix]
	)
	tray_menu.set_item_checked(tray_menu.get_item_index(TRAY_CMD_TOGGLE_VISIBLE), _kuromi_visible)
	var gm_idx := tray_menu.get_item_index(TRAY_CMD_GAMING_MODE)
	if gm_idx >= 0:
		tray_menu.set_item_checked(gm_idx, _is_gaming_mode_active())
		if _manual_gaming_mode:
			tray_menu.set_item_text(gm_idx, "Gaming Mode (Click-Through)")
		elif _auto_gaming_mode and _fullscreen_detected:
			tray_menu.set_item_text(gm_idx, "Gaming Mode (Auto — Fullscreen)")
		else:
			tray_menu.set_item_text(gm_idx, "Gaming Mode (Click-Through)")
	var upd_idx := tray_menu.get_item_index(TRAY_CMD_UPDATE)
	if upd_idx >= 0 and updater != null:
		var u_state := updater.get_state()
		if str(u_state.get("status", "")) == "update_available":
			tray_menu.set_item_text(upd_idx, "⬆ Update Available (v%s)" % str(u_state.get("latest_version", "")))
		elif str(u_state.get("status", "")) == "downloading":
			tray_menu.set_item_text(upd_idx, "Downloading Update...")
		else:
			tray_menu.set_item_text(upd_idx, "Check for Updates (v%s)" % TaskTapperData.APP_VERSION)


func _connect_ui_signals() -> void:
	hub_window.customization_applied.connect(_apply_customization)
	hub_window.size_selected.connect(_resize_window)
	hub_window.always_on_top_toggled.connect(func(enabled: bool):
		_always_on_top = enabled
		if DisplayServer.get_name() != "headless":
			get_window().always_on_top = _always_on_top
		_save_settings()
		_refresh_hub_if_visible()
	)
	hub_window.alternate_hands_toggled.connect(func(enabled: bool):
		_alternate_hands = enabled
		_save_settings()
		_refresh_hub_if_visible()
	)
	hub_window.show_counter_toggled.connect(func(enabled: bool):
		_show_counter = enabled
		_update_counter_ui()
		_save_settings()
		_refresh_hub_if_visible()
	)
	hub_window.auto_gaming_mode_toggled.connect(func(enabled: bool):
		_auto_gaming_mode = enabled
		_apply_gaming_mode_state()
		_save_settings()
		_refresh_hub_if_visible()
	)
	hub_window.manual_gaming_mode_toggled.connect(func(enabled: bool):
		_manual_gaming_mode = enabled
		_apply_gaming_mode_state()
		_save_settings()
		_refresh_hub_if_visible()
	)
	hub_window.check_updates_requested.connect(func(): updater.check_for_updates(false))
	hub_window.install_update_requested.connect(func(): updater.start_update())
	updater.status_changed.connect(func(u_state: Dictionary):
		_sync_tray_menu()
		if hub_window.visible:
			hub_window.update_updater_state(u_state)
	)
	hub_window.quit_requested.connect(func(): get_tree().quit())

	hub_window.task_added.connect(add_task)
	hub_window.task_extended.connect(extend_task)
	hub_window.task_solved.connect(solve_task)
	hub_window.task_deleted.connect(delete_task)
	hub_window.test_reminder_requested.connect(_trigger_test_reminder)

	reminder_popup.extend_task_clicked.connect(extend_task)
	reminder_popup.solve_task_clicked.connect(solve_task)
	reminder_popup.open_tasks_clicked.connect(func(): _open_hub("tasks"))
	reminder_popup.idle_dismissed.connect(func():
		_idle_prompt_timer = IDLE_PROMPT_SEC
		_save_settings()
	)


func _start_input_hook() -> void:
	var err := _udp.bind(0, "127.0.0.1")
	if err != OK:
		push_warning("Failed to bind UDP listener for input hook: %s" % err)
		return
	var port := _udp.get_local_port()
	var hook_path := _resolve_hook_path()
	if hook_path.is_empty():
		push_warning("input-hook.exe not found; global input hooks disabled.")
		return
	_hook_pid = OS.create_process(hook_path, [str(port), str(OS.get_process_id())])


func _resolve_hook_path() -> String:
	if OS.has_feature("editor"):
		var dev_path := ProjectSettings.globalize_path("res://bin/input-hook.exe")
		if FileAccess.file_exists(dev_path):
			return dev_path

	var exe_dir := OS.get_executable_path().get_base_dir()
	for path in [exe_dir.path_join("input-hook.exe"), exe_dir.path_join("bin/input-hook.exe")]:
		if FileAccess.file_exists(path):
			return path

	if FileAccess.file_exists("res://bin/input-hook.exe"):
		var embedded := FileAccess.get_file_as_bytes("res://bin/input-hook.exe")
		if embedded.is_empty():
			return ""
		var user_path := ProjectSettings.globalize_path("user://input-hook.exe")
		var needs_write := true
		if FileAccess.file_exists(user_path):
			var existing := FileAccess.get_file_as_bytes(user_path)
			if existing == embedded:
				needs_write = false
		if needs_write:
			var f := FileAccess.open(user_path, FileAccess.WRITE)
			if f == null:
				return ""
			f.store_buffer(embedded)
			f.close()
		return user_path

	return ""


func _process(delta: float) -> void:
	while _udp.get_available_packet_count() > 0:
		var pkt := _udp.get_packet()
		if pkt.size() < 6:
			continue
		var kind := pkt[0]
		var is_down := pkt[1] != 0
		var code := pkt.decode_u32(2)

		if kind == KIND_FULLSCREEN:
			if _fullscreen_detected != is_down:
				_fullscreen_detected = is_down
				_apply_gaming_mode_state()
				_refresh_hub_if_visible()
			continue

		var input_key := (int(kind) << 24) | int(code)

		if is_down:
			if not _pressed_inputs.has(input_key):
				_pressed_inputs[input_key] = true
				register_tap(kind, code)
				if kind == KIND_MOUSE and code == MOUSE_RIGHT and _is_gaming_mode_active() and _kuromi_visible and _is_shift_held() and DisplayServer.get_name() != "headless":
					if _overlay_rect().has_point(DisplayServer.mouse_get_position()):
						_open_hub("tasks" if _counting_paused else "customization")
		else:
			_pressed_inputs.erase(input_key)
			if _pressed_inputs.is_empty() and _release_timer <= 0.0:
				_release_timer = RELEASE_HOLD_SEC

	if _release_timer > 0.0:
		_release_timer -= delta
		if _release_timer <= 0.0 and _pressed_inputs.is_empty() and _current_pose != Pose.IDLE:
			_set_pose(Pose.IDLE)

	tick_task_timers(delta)


func register_tap(kind: int, code: int) -> void:
	if not _counting_paused:
		_tap_count += 1
		if _tap_count % 25 == 0:
			_save_settings()
		_update_counter_ui()
		_sync_tray_menu()
		if hub_window.visible:
			hub_window.update_live_counters(_tap_count, _counting_paused, _solved_tasks)

	_set_pose(_classify_input(kind, code))
	_play_tap_bounce()
	_release_timer = RELEASE_HOLD_SEC


func tick_task_timers(delta: float) -> void:
	if _tasks.is_empty():
		if _counting_paused:
			_counting_paused = false
			_pending_task_id = ""
			_update_counter_ui()
		_idle_prompt_timer -= delta
		if _idle_prompt_timer <= 0.0:
			_idle_prompt_timer = IDLE_PROMPT_SEC
			_save_settings()
			if DisplayServer.get_name() != "headless" and not _is_gaming_mode_active():
				reminder_popup.show_idle_prompt(_costume, _overlay_rect())
	else:
		if not _counting_paused:
			for t in _tasks:
				t["remaining_sec"] = float(t["remaining_sec"]) - delta
				if float(t["remaining_sec"]) <= 0.0:
					t["remaining_sec"] = 0.0
					_pending_task_id = str(t["id"])
					_counting_paused = true
					_update_counter_ui()
					_sync_tray_menu()
					_save_settings()
					_refresh_hub_if_visible()
					if DisplayServer.get_name() != "headless":
						reminder_popup.show_task_reminder(_pending_task_id, str(t["title"]), _costume, _overlay_rect())
					break

	if hub_window.visible:
		_hub_tick_accum += delta
		if _hub_tick_accum >= 0.5:
			_hub_tick_accum = 0.0
			hub_window.update_task_timers_only(_build_state_snapshot())


func add_task(title: String) -> String:
	var clean := title.strip_edges()
	if clean.is_empty():
		return ""
	var tid := "task_%d" % _next_task_seq
	_next_task_seq += 1
	_tasks.append({
		"id": tid,
		"title": clean,
		"remaining_sec": TASK_REMINDER_SEC,
	})
	_idle_prompt_timer = IDLE_PROMPT_SEC
	_save_settings()
	_refresh_hub_if_visible()
	return tid


func extend_task(task_id: String) -> void:
	for t in _tasks:
		if str(t["id"]) == task_id:
			t["remaining_sec"] = TASK_REMINDER_SEC
			break
	if _pending_task_id == task_id:
		_pending_task_id = ""
		_counting_paused = false
		_update_counter_ui()
		_sync_tray_menu()
	_save_settings()
	_refresh_hub_if_visible()


func solve_task(task_id: String) -> void:
	for i in range(_tasks.size() - 1, -1, -1):
		if str(_tasks[i]["id"]) == task_id:
			_tasks.remove_at(i)
			_solved_tasks += 1
			break
	if _pending_task_id == task_id:
		_pending_task_id = ""
		_counting_paused = false
	if _tasks.is_empty():
		_idle_prompt_timer = IDLE_PROMPT_SEC
	_update_counter_ui()
	_sync_tray_menu()
	_save_settings()
	_refresh_hub_if_visible()


func delete_task(task_id: String) -> void:
	for i in range(_tasks.size() - 1, -1, -1):
		if str(_tasks[i]["id"]) == task_id:
			_tasks.remove_at(i)
			break
	if _pending_task_id == task_id:
		_pending_task_id = ""
		_counting_paused = false
	if _tasks.is_empty():
		_idle_prompt_timer = IDLE_PROMPT_SEC
	_update_counter_ui()
	_sync_tray_menu()
	_save_settings()
	_refresh_hub_if_visible()


func _trigger_test_reminder() -> void:
	if _tasks.is_empty():
		_idle_prompt_timer = 0.0
		tick_task_timers(0.0)
	else:
		_tasks[0]["remaining_sec"] = 0.0
		tick_task_timers(0.0)


func _classify_input(kind: int, code: int) -> Pose:
	if _alternate_hands:
		_space_toggle = not _space_toggle
		return Pose.RIGHT_HAND if _space_toggle else Pose.LEFT_HAND

	if kind == KIND_MOUSE:
		if code == MOUSE_LEFT:
			return Pose.RIGHT_HAND
		if code == MOUSE_RIGHT:
			return Pose.LEFT_HAND
		_space_toggle = not _space_toggle
		return Pose.RIGHT_HAND if _space_toggle else Pose.LEFT_HAND

	if code == 0x20:
		_space_toggle = not _space_toggle
		return Pose.RIGHT_HAND if _space_toggle else Pose.LEFT_HAND

	if LEFT_KEYBOARD_VKS.has(code):
		return Pose.RIGHT_HAND
	return Pose.LEFT_HAND


func _set_pose(pose: Pose) -> void:
	if _current_pose == pose:
		return
	_current_pose = pose
	_apply_current_pose_texture()


func _apply_keyboard_texture() -> void:
	var kb_data: Dictionary = TaskTapperData.resolve_keyboard_skin(_costume, _keyboard_skin)
	keyboard_sprite.texture = kb_data["texture"]


func _apply_current_pose_texture() -> void:
	var set_data: Dictionary = TaskTapperData.COSTUMES.get(_costume, TaskTapperData.COSTUMES["classic"])
	match _current_pose:
		Pose.IDLE:
			sprite.texture = set_data["idle"]
		Pose.RIGHT_HAND:
			sprite.texture = set_data["right"]
		Pose.LEFT_HAND:
			sprite.texture = set_data["left"]


func _apply_customization(costume_id: String, keyboard_skin_id: String, deco_id: String) -> void:
	var changed := false
	if TaskTapperData.COSTUMES.has(costume_id) and TaskTapperData.is_costume_unlocked(costume_id, _tap_count) and _costume != costume_id:
		_costume = costume_id
		_apply_current_pose_texture()
		_apply_keyboard_texture()
		_update_tray_icon()
		changed = true
	if TaskTapperData.KEYBOARD_SKINS.has(keyboard_skin_id) and TaskTapperData.is_keyboard_unlocked(keyboard_skin_id, _tap_count) and _keyboard_skin != keyboard_skin_id:
		_keyboard_skin = keyboard_skin_id
		_apply_keyboard_texture()
		changed = true
	if TaskTapperData.COUNTER_DECORATIONS.has(deco_id) and _counter_deco != deco_id:
		_counter_deco = deco_id
		changed = true
	if changed:
		_apply_badge_theme()
		_save_settings()
	if hub_window.visible:
		var snap := _build_state_snapshot()
		snap["reset_draft"] = true
		hub_window.update_state(snap)


func _play_tap_bounce() -> void:
	mascot_rig.pivot_offset = size * 0.5
	if _bounce_tween != null and _bounce_tween.is_running():
		_bounce_tween.kill()
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(mascot_rig, "scale", Vector2(1.03, 0.97), 0.03)
	_bounce_tween.tween_property(mascot_rig, "scale", Vector2.ONE, 0.04)


func _is_gaming_mode_active() -> bool:
	return _manual_gaming_mode or (_auto_gaming_mode and _fullscreen_detected)


func _is_shift_held() -> bool:
	var lshift_key := (int(KIND_KEYBOARD) << 24) | VK_LSHIFT
	var rshift_key := (int(KIND_KEYBOARD) << 24) | VK_RSHIFT
	return _pressed_inputs.has(lshift_key) or _pressed_inputs.has(rshift_key)


func _apply_gaming_mode_state() -> void:
	var active := _is_gaming_mode_active()
	if DisplayServer.get_name() != "headless":
		get_window().mouse_passthrough = active
		tray_icon.tooltip = "Task-Tapper (Gaming Mode — Click-Through)" if active else "Task-Tapper (Kuromi)"
	_sync_tray_menu()


func _gui_input(event: InputEvent) -> void:
	if _is_gaming_mode_active():
		if event is InputEventMouseButton:
			var mb_gm := event as InputEventMouseButton
			if mb_gm.pressed and mb_gm.button_index == MOUSE_BUTTON_RIGHT and mb_gm.shift_pressed:
				_open_hub("tasks" if _counting_paused else "customization")
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_left_pressing = true
				_did_drag = false
				_left_press_pos = DisplayServer.mouse_get_position()
			else:
				if _left_pressing and not _did_drag:
					_show_current_task_bubble()
				_left_pressing = false
				_did_drag = false
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
			_open_hub("tasks" if _counting_paused else "customization")
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_resize_window(_window_size + SIZE_STEP)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_resize_window(_window_size - SIZE_STEP)
	elif event is InputEventMouseMotion and _left_pressing:
		var dist := Vector2(DisplayServer.mouse_get_position() - _left_press_pos).length()
		if dist >= DRAG_THRESHOLD_PX:
			_did_drag = true
			_left_pressing = false
			DisplayServer.window_start_drag()


func _show_current_task_bubble() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _tasks.is_empty():
		reminder_popup.show_idle_prompt(_costume, _overlay_rect())
		return
	if _counting_paused and not _pending_task_id.is_empty():
		for t in _tasks:
			if str(t["id"]) == _pending_task_id:
				reminder_popup.show_task_reminder(_pending_task_id, str(t["title"]), _costume, _overlay_rect())
				return
	var next_task: Dictionary = _tasks[0]
	for t in _tasks:
		if float(t.get("remaining_sec", 3600.0)) < float(next_task.get("remaining_sec", 3600.0)):
			next_task = t
	reminder_popup.show_current_task_info(
		str(next_task["id"]),
		str(next_task["title"]),
		float(next_task.get("remaining_sec", 3600.0)),
		_tasks.size() - 1,
		_costume,
		_overlay_rect()
	)


func _open_hub(page: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var snap := _build_state_snapshot()
	snap["reset_draft"] = true
	hub_window.update_state(snap)
	hub_window.switch_page(page)
	hub_window.popup_centered()
	hub_window.grab_focus()


func _refresh_hub_if_visible() -> void:
	if hub_window.visible:
		hub_window.update_state(_build_state_snapshot())


func _build_state_snapshot() -> Dictionary:
	return {
		"tap_count": _tap_count,
		"solved_tasks": _solved_tasks,
		"counting_paused": _counting_paused,
		"pending_task_id": _pending_task_id,
		"show_counter": _show_counter,
		"always_on_top": _always_on_top,
		"alternate_hands": _alternate_hands,
		"auto_gaming_mode": _auto_gaming_mode,
		"manual_gaming_mode": _manual_gaming_mode,
		"fullscreen_detected": _fullscreen_detected,
		"costume": _costume,
		"keyboard_skin": _keyboard_skin,
		"counter_deco": _counter_deco,
		"window_size": _window_size,
		"tasks": _tasks.duplicate(true),
		"idle_prompt_sec": _idle_prompt_timer,
		"updater": updater.get_state() if updater != null else {},
	}


func _overlay_rect() -> Rect2i:
	if DisplayServer.get_name() == "headless":
		return Rect2i(0, 0, _window_size, _window_size)
	var win := get_window()
	return Rect2i(win.position, win.size)


func _on_tray_pressed(mouse_button: int, _position: Vector2i) -> void:
	if mouse_button == MOUSE_BUTTON_LEFT:
		_toggle_kuromi_visible()
	elif mouse_button == MOUSE_BUTTON_RIGHT:
		_sync_tray_menu()


func _on_tray_menu_id_pressed(id: int) -> void:
	match id:
		TRAY_CMD_OPEN_STUDIO:
			_open_hub("customization")
		TRAY_CMD_OPEN_TASKS:
			_open_hub("tasks")
		TRAY_CMD_TOGGLE_VISIBLE:
			_toggle_kuromi_visible()
		TRAY_CMD_GAMING_MODE:
			_manual_gaming_mode = not _manual_gaming_mode
			_apply_gaming_mode_state()
			_save_settings()
			_refresh_hub_if_visible()
		TRAY_CMD_UPDATE:
			if updater != null and str(updater.get_state().get("status", "")) == "update_available":
				_open_hub("settings")
			else:
				_open_hub("settings")
				if updater != null:
					updater.check_for_updates(false)
		TRAY_CMD_EXIT:
			get_tree().quit()


func _toggle_kuromi_visible() -> void:
	_kuromi_visible = not _kuromi_visible
	if DisplayServer.get_name() != "headless":
		get_window().visible = _kuromi_visible
	_sync_tray_menu()


func _resize_window(new_size: int) -> void:
	var clamped := clampi(new_size, MIN_SIZE, MAX_SIZE)
	if clamped == _window_size:
		return
	_window_size = clamped
	if DisplayServer.get_name() != "headless":
		get_window().size = Vector2i(clamped, clamped)
	mascot_rig.pivot_offset = Vector2(clamped, clamped) * 0.5
	_apply_badge_theme()
	_save_settings()
	_refresh_hub_if_visible()


func _apply_badge_theme() -> void:
	TaskTapperData.apply_counter_badge_style(
		counter_badge, counter_label, _costume, _counter_deco, _window_size, _counting_paused
	)


func _update_counter_ui() -> void:
	counter_badge.visible = _show_counter
	var txt := TaskTapperData.format_count(_tap_count)
	counter_label.text = ("⏸ " + txt) if _counting_paused else txt
	_apply_badge_theme()


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		_tap_count = int(cfg.get_value("stats", "tap_count", 0))
		_solved_tasks = int(cfg.get_value("stats", "solved_tasks", 0))
		_show_counter = bool(cfg.get_value("ui", "show_counter", true))
		_always_on_top = bool(cfg.get_value("ui", "always_on_top", true))
		_alternate_hands = bool(cfg.get_value("ui", "alternate_hands", true))
		_auto_gaming_mode = bool(cfg.get_value("ui", "auto_gaming_mode", true))
		_manual_gaming_mode = bool(cfg.get_value("ui", "manual_gaming_mode", false))

		var saved_costume := str(cfg.get_value("ui", "costume", "classic"))
		if TaskTapperData.COSTUMES.has(saved_costume) and TaskTapperData.is_costume_unlocked(saved_costume, _tap_count):
			_costume = saved_costume
		else:
			_costume = "classic"

		var saved_kb := str(cfg.get_value("ui", "keyboard_skin", "match_costume"))
		if TaskTapperData.KEYBOARD_SKINS.has(saved_kb) and TaskTapperData.is_keyboard_unlocked(saved_kb, _tap_count):
			_keyboard_skin = saved_kb
		else:
			_keyboard_skin = "match_costume"

		var saved_deco := str(cfg.get_value("ui", "counter_deco", "match_costume"))
		_counter_deco = saved_deco if TaskTapperData.COUNTER_DECORATIONS.has(saved_deco) else "match_costume"

		_window_size = clampi(int(cfg.get_value("ui", "window_size", 256)), MIN_SIZE, MAX_SIZE)

		var raw_tasks = cfg.get_value("tasks", "items", [])
		if raw_tasks is Array:
			_tasks.clear()
			for item in raw_tasks:
				if item is Dictionary and item.has("title"):
					var tid := str(item.get("id", "task_%d" % _next_task_seq))
					_next_task_seq += 1
					_tasks.append({
						"id": tid,
						"title": str(item["title"]),
						"remaining_sec": clampf(float(item.get("remaining_sec", TASK_REMINDER_SEC)), 1.0, TASK_REMINDER_SEC),
					})
		_idle_prompt_timer = clampf(float(cfg.get_value("tasks", "idle_prompt_sec", IDLE_PROMPT_SEC)), 1.0, IDLE_PROMPT_SEC)


func _load_saved_position() -> Vector2i:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		var pos = cfg.get_value("ui", "window_pos", Vector2i(-1, -1))
		if pos is Vector2i:
			return pos
	return Vector2i(-1, -1)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "tap_count", _tap_count)
	cfg.set_value("stats", "solved_tasks", _solved_tasks)
	cfg.set_value("ui", "show_counter", _show_counter)
	cfg.set_value("ui", "always_on_top", _always_on_top)
	cfg.set_value("ui", "alternate_hands", _alternate_hands)
	cfg.set_value("ui", "auto_gaming_mode", _auto_gaming_mode)
	cfg.set_value("ui", "manual_gaming_mode", _manual_gaming_mode)
	cfg.set_value("ui", "costume", _costume)
	cfg.set_value("ui", "keyboard_skin", _keyboard_skin)
	cfg.set_value("ui", "counter_deco", _counter_deco)
	cfg.set_value("ui", "window_size", _window_size)
	if DisplayServer.get_name() != "headless":
		cfg.set_value("ui", "window_pos", get_window().position)
	cfg.set_value("tasks", "items", _tasks)
	cfg.set_value("tasks", "idle_prompt_sec", _idle_prompt_timer)
	cfg.save(SETTINGS_PATH)


func _exit_tree() -> void:
	_save_settings()
	if _hook_pid > 0:
		OS.kill(_hook_pid)
		_hook_pid = -1
