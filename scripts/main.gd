extends Control

const COSTUMES := {
	"classic": {
		"idle": preload("res://assets/kuromi_idle.png"),
		"right": preload("res://assets/kuromi_right_hit.png"),
		"left": preload("res://assets/kuromi_left_hit.png"),
		"badge_bg": Color(0.118, 0.094, 0.157, 0.93),
		"badge_border": Color(1.0, 0.549, 0.776, 1.0),
		"badge_shadow": Color(0.071, 0.051, 0.102, 0.95),
		"badge_text": Color(1.0, 0.910, 0.957, 1.0),
		"badge_text_outline": Color(0.169, 0.106, 0.220, 1.0),
	},
	"dino": {
		"idle": preload("res://assets/kuromi_dino_idle.png"),
		"right": preload("res://assets/kuromi_dino_right_hit.png"),
		"left": preload("res://assets/kuromi_dino_left_hit.png"),
		"badge_bg": Color(0.133, 0.290, 0.173, 0.93),
		"badge_border": Color(0.773, 0.933, 0.463, 1.0),
		"badge_shadow": Color(0.078, 0.180, 0.106, 0.95),
		"badge_text": Color(0.957, 1.0, 0.863, 1.0),
		"badge_text_outline": Color(0.094, 0.220, 0.125, 1.0),
	},
	"spiderman": {
		"idle": preload("res://assets/kuromi_spidey_idle.png"),
		"right": preload("res://assets/kuromi_spidey_right_hit.png"),
		"left": preload("res://assets/kuromi_spidey_left_hit.png"),
		"badge_bg": Color(0.078, 0.149, 0.310, 0.94),
		"badge_border": Color(0.910, 0.137, 0.180, 1.0),
		"badge_shadow": Color(0.043, 0.067, 0.141, 0.95),
		"badge_text": Color(1.0, 1.0, 1.0, 1.0),
		"badge_text_outline": Color(0.102, 0.039, 0.063, 1.0),
	},
}

const SETTINGS_PATH := "user://settings.cfg"
const MIN_SIZE := 128
const MAX_SIZE := 512
const SIZE_STEP := 32
const RELEASE_HOLD_SEC := 0.08

const KIND_KEYBOARD := 1
const KIND_MOUSE := 2

const MOUSE_LEFT := 1
const MOUSE_RIGHT := 2

const CMD_COUNT_HEADER := 0
const CMD_TOGGLE_VISIBLE := 1
const CMD_TOGGLE_COUNTER := 2
const CMD_RESET_COUNTER := 3
const CMD_ALWAYS_ON_TOP := 4
const CMD_SIZE_SMALL := 5
const CMD_SIZE_MEDIUM := 6
const CMD_SIZE_LARGE := 7
const CMD_EXIT := 8
const CMD_ALTERNATE_HANDS := 9
const CMD_COSTUME_CLASSIC := 10
const CMD_COSTUME_DINO := 11
const CMD_COSTUME_SPIDERMAN := 12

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

@onready var sprite: TextureRect = $KuromiSprite
@onready var counter_badge: PanelContainer = $CounterBadge
@onready var counter_label: Label = $CounterBadge/CounterLabel
@onready var context_menu: PopupMenu = $ContextMenu
@onready var tray_menu: PopupMenu = $TrayMenu
@onready var tray_icon: StatusIndicator = $TrayIcon

var _udp := PacketPeerUDP.new()
var _hook_pid: int = -1
var _pressed_inputs: Dictionary = {}
var _space_toggle: bool = false
var _release_timer: float = 0.0
var _current_pose: Pose = Pose.IDLE
var _bounce_tween: Tween

var _tap_count: int = 0
var _show_counter: bool = true
var _always_on_top: bool = true
var _kuromi_visible: bool = true
var _alternate_hands: bool = true
var _costume: String = "classic"
var _window_size: int = 256


func _ready() -> void:
	_load_settings()
	_apply_current_pose_texture()
	_apply_badge_theme()
	sprite.pivot_offset = size * 0.5

	_update_counter_ui()
	_setup_menus()

	if DisplayServer.get_name() == "headless":
		return

	_configure_window()
	_setup_tray_icon()
	_start_input_hook()


func _configure_window() -> void:
	var win := get_window()
	win.borderless = true
	win.transparent = true
	win.transparent_bg = true
	win.always_on_top = _always_on_top
	win.size = Vector2i(_window_size, _window_size)
	_apply_badge_scale()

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
	var idle_tex: Texture2D = COSTUMES[_costume]["idle"]
	var img := idle_tex.get_image()
	if img != null:
		var head := img.get_region(Rect2i(192, 150, 640, 640))
		head.resize(32, 32, Image.INTERPOLATE_NEAREST)
		tray_icon.icon = ImageTexture.create_from_image(head)


func _setup_menus() -> void:
	for menu in [context_menu, tray_menu]:
		menu.clear()
		menu.add_item("Taps: 0", CMD_COUNT_HEADER)
		menu.set_item_disabled(0, true)
		menu.add_separator()
		menu.add_check_item("Show Kuromi", CMD_TOGGLE_VISIBLE)
		menu.add_check_item("Show Counter", CMD_TOGGLE_COUNTER)
		menu.add_item("Reset Counter", CMD_RESET_COUNTER)
		menu.add_check_item("Alternate Hands", CMD_ALTERNATE_HANDS)
		menu.add_check_item("Always on Top", CMD_ALWAYS_ON_TOP)
		menu.add_separator()
		menu.add_check_item("Costume: Classic", CMD_COSTUME_CLASSIC)
		menu.add_check_item("Costume: Green Dino", CMD_COSTUME_DINO)
		menu.add_check_item("Costume: Spider-Man", CMD_COSTUME_SPIDERMAN)
		menu.add_separator()
		menu.add_check_item("Size: Small (192px)", CMD_SIZE_SMALL)
		menu.add_check_item("Size: Medium (256px)", CMD_SIZE_MEDIUM)
		menu.add_check_item("Size: Large (384px)", CMD_SIZE_LARGE)
		menu.add_separator()
		menu.add_item("Exit", CMD_EXIT)
		menu.id_pressed.connect(_on_menu_id_pressed)
	_sync_menu_state(context_menu)
	_sync_menu_state(tray_menu)


func _sync_menu_state(menu: PopupMenu) -> void:
	menu.set_item_text(menu.get_item_index(CMD_COUNT_HEADER), "Taps: %s" % _format_count(_tap_count))
	menu.set_item_checked(menu.get_item_index(CMD_TOGGLE_VISIBLE), _kuromi_visible)
	menu.set_item_checked(menu.get_item_index(CMD_TOGGLE_COUNTER), _show_counter)
	menu.set_item_checked(menu.get_item_index(CMD_ALTERNATE_HANDS), _alternate_hands)
	menu.set_item_checked(menu.get_item_index(CMD_ALWAYS_ON_TOP), _always_on_top)
	menu.set_item_checked(menu.get_item_index(CMD_COSTUME_CLASSIC), _costume == "classic")
	menu.set_item_checked(menu.get_item_index(CMD_COSTUME_DINO), _costume == "dino")
	menu.set_item_checked(menu.get_item_index(CMD_COSTUME_SPIDERMAN), _costume == "spiderman")
	menu.set_item_checked(menu.get_item_index(CMD_SIZE_SMALL), _window_size == 192)
	menu.set_item_checked(menu.get_item_index(CMD_SIZE_MEDIUM), _window_size == 256)
	menu.set_item_checked(menu.get_item_index(CMD_SIZE_LARGE), _window_size == 384)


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

	# Exported single-file build: extract embedded bin/input-hook.exe to user://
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
		var input_key := (int(kind) << 24) | int(code)

		if is_down:
			if not _pressed_inputs.has(input_key):
				_pressed_inputs[input_key] = true
				_tap_count += 1
				if _tap_count % 25 == 0:
					_save_settings()
				_update_counter_ui()
				_set_pose(_classify_input(kind, code))
				_play_tap_bounce()
				_release_timer = RELEASE_HOLD_SEC
		else:
			_pressed_inputs.erase(input_key)
			if _pressed_inputs.is_empty() and _release_timer <= 0.0:
				_release_timer = RELEASE_HOLD_SEC

	if _release_timer > 0.0:
		_release_timer -= delta
		if _release_timer <= 0.0 and _pressed_inputs.is_empty() and _current_pose != Pose.IDLE:
			_set_pose(Pose.IDLE)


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

	if code == 0x20: # Spacebar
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


func _apply_current_pose_texture() -> void:
	var set_data: Dictionary = COSTUMES.get(_costume, COSTUMES["classic"])
	match _current_pose:
		Pose.IDLE:
			sprite.texture = set_data["idle"]
		Pose.RIGHT_HAND:
			sprite.texture = set_data["right"]
		Pose.LEFT_HAND:
			sprite.texture = set_data["left"]


func _set_costume(costume_id: String) -> void:
	if not COSTUMES.has(costume_id) or _costume == costume_id:
		return
	_costume = costume_id
	_apply_current_pose_texture()
	_apply_badge_theme()
	_update_tray_icon()
	_save_settings()
	_sync_menu_state(context_menu)
	_sync_menu_state(tray_menu)


func _play_tap_bounce() -> void:
	sprite.pivot_offset = size * 0.5
	if _bounce_tween != null and _bounce_tween.is_running():
		_bounce_tween.kill()
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(sprite, "scale", Vector2(1.03, 0.97), 0.03)
	_bounce_tween.tween_property(sprite, "scale", Vector2.ONE, 0.04)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			DisplayServer.window_start_drag()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_sync_menu_state(context_menu)
			var pos := DisplayServer.mouse_get_position()
			context_menu.popup(Rect2i(pos, Vector2i.ZERO))
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_resize_window(_window_size + SIZE_STEP)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_resize_window(_window_size - SIZE_STEP)


func _on_tray_pressed(mouse_button: int, _position: Vector2i) -> void:
	if mouse_button == MOUSE_BUTTON_LEFT:
		_toggle_kuromi_visible()
	elif mouse_button == MOUSE_BUTTON_RIGHT:
		_sync_menu_state(tray_menu)


func _on_menu_id_pressed(id: int) -> void:
	match id:
		CMD_TOGGLE_VISIBLE:
			_toggle_kuromi_visible()
		CMD_TOGGLE_COUNTER:
			_show_counter = not _show_counter
			_update_counter_ui()
			_save_settings()
		CMD_RESET_COUNTER:
			_tap_count = 0
			_update_counter_ui()
			_save_settings()
		CMD_ALTERNATE_HANDS:
			_alternate_hands = not _alternate_hands
			_save_settings()
		CMD_ALWAYS_ON_TOP:
			_always_on_top = not _always_on_top
			get_window().always_on_top = _always_on_top
			_save_settings()
		CMD_COSTUME_CLASSIC:
			_set_costume("classic")
		CMD_COSTUME_DINO:
			_set_costume("dino")
		CMD_COSTUME_SPIDERMAN:
			_set_costume("spiderman")
		CMD_SIZE_SMALL:
			_resize_window(192)
		CMD_SIZE_MEDIUM:
			_resize_window(256)
		CMD_SIZE_LARGE:
			_resize_window(384)
		CMD_EXIT:
			get_tree().quit()
	_sync_menu_state(tray_menu)


func _toggle_kuromi_visible() -> void:
	_kuromi_visible = not _kuromi_visible
	get_window().visible = _kuromi_visible
	_sync_menu_state(tray_menu)


func _resize_window(new_size: int) -> void:
	var clamped := clampi(new_size, MIN_SIZE, MAX_SIZE)
	if clamped == _window_size:
		return
	_window_size = clamped
	get_window().size = Vector2i(clamped, clamped)
	sprite.pivot_offset = Vector2(clamped, clamped) * 0.5
	_apply_badge_scale()
	_save_settings()


func _apply_badge_scale() -> void:
	_apply_badge_theme()


func _apply_badge_theme() -> void:
	var c: Dictionary = COSTUMES.get(_costume, COSTUMES["classic"])
	var font_sz := 8 if _window_size < 200 else (11 if _window_size < 350 else 15)
	var border_w := 2 if _window_size < 350 else 3
	var pad_x := 5.0 if _window_size < 200 else (7.0 if _window_size < 350 else 10.0)
	var pad_y := 1.0 if _window_size < 200 else (2.0 if _window_size < 350 else 3.0)

	var style := StyleBoxFlat.new()
	style.bg_color = c["badge_bg"]
	style.border_color = c["badge_border"]
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(6)
	style.shadow_color = c["badge_shadow"]
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 1)
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	counter_badge.add_theme_stylebox_override("panel", style)

	counter_label.add_theme_font_size_override("font_size", font_sz)
	counter_label.add_theme_color_override("font_color", c["badge_text"])
	counter_label.add_theme_color_override("font_outline_color", c["badge_text_outline"])
	counter_label.add_theme_constant_override("outline_size", 2)


func _update_counter_ui() -> void:
	counter_badge.visible = _show_counter
	counter_label.text = _format_count(_tap_count)


func _format_count(n: int) -> String:
	var s := str(n)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return out


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		_tap_count = int(cfg.get_value("stats", "tap_count", 0))
		_show_counter = bool(cfg.get_value("ui", "show_counter", true))
		_always_on_top = bool(cfg.get_value("ui", "always_on_top", true))
		_alternate_hands = bool(cfg.get_value("ui", "alternate_hands", true))
		var saved_costume := str(cfg.get_value("ui", "costume", "classic"))
		_costume = saved_costume if COSTUMES.has(saved_costume) else "classic"
		_window_size = clampi(int(cfg.get_value("ui", "window_size", 256)), MIN_SIZE, MAX_SIZE)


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
	cfg.set_value("ui", "show_counter", _show_counter)
	cfg.set_value("ui", "always_on_top", _always_on_top)
	cfg.set_value("ui", "alternate_hands", _alternate_hands)
	cfg.set_value("ui", "costume", _costume)
	cfg.set_value("ui", "window_size", _window_size)
	if DisplayServer.get_name() != "headless":
		cfg.set_value("ui", "window_pos", get_window().position)
	cfg.save(SETTINGS_PATH)


func _exit_tree() -> void:
	_save_settings()
	if _hook_pid > 0:
		OS.kill(_hook_pid)
		_hook_pid = -1
