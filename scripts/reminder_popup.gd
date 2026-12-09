extends Window

signal extend_task_clicked(task_id: String)
signal solve_task_clicked(task_id: String)
signal open_tasks_clicked()
signal idle_dismissed()

const C_CARAMEL := Color(0.553, 0.365, 0.255, 1.0)
const C_CREAM := Color(1.0, 0.973, 0.925, 1.0)
const C_COCOA := Color(0.353, 0.231, 0.157, 1.0)
const C_COCOA_MUTED := Color(0.49, 0.36, 0.28, 1.0)
const C_HONEY := Color(1.0, 0.851, 0.569, 1.0)
const C_SAGE := Color(0.847, 0.925, 0.784, 1.0)
const C_SAND := Color(0.945, 0.890, 0.800, 1.0)

@onready var bg: PanelContainer = $Bg
@onready var portrait_circle: PanelContainer = $Bg/VBox/TopRow/PortraitCircle
@onready var portrait: TextureRect = $Bg/VBox/TopRow/PortraitCircle/Portrait
@onready var headline: Label = $Bg/VBox/TopRow/TextCol/HeadBar/Headline
@onready var close_btn: Button = $Bg/VBox/TopRow/TextCol/HeadBar/CloseBtn
@onready var body: Label = $Bg/VBox/TopRow/TextCol/Body
@onready var extend_btn: Button = $Bg/VBox/BtnRow/ExtendBtn
@onready var solve_btn: Button = $Bg/VBox/BtnRow/SolveBtn
@onready var open_tasks_btn: Button = $Bg/VBox/BtnRow/OpenTasksBtn
@onready var add_task_btn: Button = $Bg/VBox/BtnRow/AddTaskBtn
@onready var later_btn: Button = $Bg/VBox/BtnRow/LaterBtn

var _current_task_id: String = ""
var _is_task_mode: bool = false


func _ready() -> void:
	close_requested.connect(_on_close_requested)
	close_btn.pressed.connect(_on_close_requested)
	_apply_style()

	bg.gui_input.connect(func(ev: InputEvent):
		if DisplayServer.get_name() == "headless":
			return
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			DisplayServer.window_start_drag(get_window_id())
	)

	extend_btn.pressed.connect(func():
		hide()
		extend_task_clicked.emit(_current_task_id)
	)
	solve_btn.pressed.connect(func():
		hide()
		solve_task_clicked.emit(_current_task_id)
	)
	open_tasks_btn.pressed.connect(func():
		open_tasks_clicked.emit()
	)
	add_task_btn.pressed.connect(func():
		hide()
		open_tasks_clicked.emit()
	)
	later_btn.pressed.connect(func():
		hide()
		idle_dismissed.emit()
	)


func show_task_reminder(task_id: String, task_title: String, costume_id: String, anchor_rect: Rect2i) -> void:
	_is_task_mode = true
	_current_task_id = task_id
	_set_portrait(costume_id)

	title = "Kuromi Task Check-In"
	headline.text = "Time's up — still on this?"
	headline.add_theme_color_override("font_color", Color(0.76, 0.34, 0.14))
	body.text = "\"%s\"\nTap counting is paused until you Extend or Solve it." % task_title

	extend_btn.visible = true
	solve_btn.visible = true
	open_tasks_btn.visible = true
	add_task_btn.visible = false
	later_btn.visible = false

	_position_near(anchor_rect)
	popup()
	grab_focus()


func show_current_task_info(
	task_id: String,
	task_title: String,
	remaining_sec: float,
	extra_count: int,
	costume_id: String,
	anchor_rect: Rect2i
) -> void:
	_is_task_mode = false
	_current_task_id = task_id
	_set_portrait(costume_id)

	title = "Current Task"
	headline.text = "Current Task"
	headline.add_theme_color_override("font_color", C_COCOA)
	var more_txt := (" (+%d more)" % extra_count) if extra_count > 0 else ""
	body.text = "\"%s\"%s\nNext check-in in %s" % [
		task_title,
		more_txt,
		TaskTapperData.format_duration(remaining_sec),
	]

	extend_btn.visible = true
	solve_btn.visible = true
	open_tasks_btn.visible = true
	add_task_btn.visible = false
	later_btn.visible = false

	_position_near(anchor_rect)
	popup()
	grab_focus()


func show_idle_prompt(costume_id: String, anchor_rect: Rect2i) -> void:
	_is_task_mode = false
	_current_task_id = ""
	_set_portrait(costume_id)

	title = "Kuromi Check-In"
	headline.text = "What's next?"
	headline.add_theme_color_override("font_color", C_COCOA)
	body.text = "No tasks are listed right now.\nYour taps are still counting — want to add a task?"

	extend_btn.visible = false
	solve_btn.visible = false
	open_tasks_btn.visible = false
	add_task_btn.visible = true
	later_btn.visible = true

	_position_near(anchor_rect)
	popup()
	grab_focus()


func _set_portrait(costume_id: String) -> void:
	var c: Dictionary = TaskTapperData.COSTUMES.get(costume_id, TaskTapperData.COSTUMES["classic"])
	portrait.texture = c["idle"]


func _position_near(anchor_rect: Rect2i) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var usable := DisplayServer.screen_get_usable_rect()
	var px := clampi(anchor_rect.position.x + (anchor_rect.size.x - size.x) / 2, usable.position.x + 8, usable.position.x + usable.size.x - size.x - 8)
	var py := anchor_rect.position.y - size.y - 12
	if py < usable.position.y + 8:
		py = anchor_rect.position.y + anchor_rect.size.y + 12
	position = Vector2i(px, clampi(py, usable.position.y + 8, usable.position.y + usable.size.y - size.y - 8))


func _on_close_requested() -> void:
	hide()
	if not _is_task_mode:
		idle_dismissed.emit()


func _style_pill(btn: Button, bg_col: Color, hover_col: Color, fg_col: Color) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = bg_col
	n.set_corner_radius_all(12)
	n.content_margin_left = 10
	n.content_margin_right = 10
	n.content_margin_top = 4
	n.content_margin_bottom = 4
	var h := n.duplicate()
	h.bg_color = hover_col
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_color_override("font_color", fg_col)
	btn.add_theme_color_override("font_hover_color", fg_col)
	btn.add_theme_color_override("font_pressed_color", fg_col)


func _apply_style() -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = C_CREAM
	s.border_color = C_CARAMEL
	s.set_border_width_all(3)
	s.set_corner_radius_all(18)
	s.set_content_margin_all(14)
	bg.add_theme_stylebox_override("panel", s)

	var ps := StyleBoxFlat.new()
	ps.bg_color = C_SAGE
	ps.set_corner_radius_all(36)
	ps.set_content_margin_all(4)
	portrait_circle.add_theme_stylebox_override("panel", ps)

	body.add_theme_color_override("font_color", C_COCOA_MUTED)
	_style_pill(close_btn, Color(0.753, 0.494, 0.365), Color(0.84, 0.56, 0.42), Color.WHITE)
	_style_pill(extend_btn, C_HONEY, Color(1.0, 0.89, 0.66), C_COCOA)
	_style_pill(solve_btn, C_SAGE, Color(0.78, 0.89, 0.70), C_COCOA)
	_style_pill(open_tasks_btn, C_SAND, Color(0.90, 0.82, 0.72), C_COCOA)
	_style_pill(add_task_btn, C_HONEY, Color(1.0, 0.89, 0.66), C_COCOA)
	_style_pill(later_btn, C_SAND, Color(0.90, 0.82, 0.72), C_COCOA)
