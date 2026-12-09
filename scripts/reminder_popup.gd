extends Window

signal extend_task_clicked(task_id: String)
signal solve_task_clicked(task_id: String)
signal open_tasks_clicked()
signal idle_dismissed()

const C_PLUM_MAIN := Color(0.145, 0.118, 0.200, 1.0)
const C_PLUM_SOFT := Color(0.239, 0.192, 0.341, 1.0)
const C_LAVENDER := Color(0.780, 0.651, 1.0, 1.0)
const C_TEXT_LIGHT := Color(0.969, 0.941, 1.0, 1.0)
const C_TEXT_MUTED := Color(0.812, 0.761, 0.902, 1.0)
const C_TEXT_DARK := Color(0.102, 0.075, 0.149, 1.0)
const C_MINT := Color(0.616, 0.878, 0.722, 1.0)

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
	headline.add_theme_color_override("font_color", Color(1.0, 0.737, 0.459))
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
	headline.add_theme_color_override("font_color", C_TEXT_LIGHT)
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
	headline.add_theme_color_override("font_color", C_TEXT_LIGHT)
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
	s.bg_color = C_PLUM_MAIN
	s.border_color = C_LAVENDER
	s.set_border_width_all(3)
	s.set_corner_radius_all(18)
	s.set_content_margin_all(14)
	bg.add_theme_stylebox_override("panel", s)

	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.227, 0.180, 0.329, 1.0)
	ps.set_corner_radius_all(36)
	ps.set_content_margin_all(4)
	portrait_circle.add_theme_stylebox_override("panel", ps)

	body.add_theme_color_override("font_color", C_TEXT_MUTED)
	_style_pill(close_btn, Color(0.275, 0.220, 0.376), Color(0.36, 0.29, 0.49), C_TEXT_LIGHT)
	_style_pill(extend_btn, C_LAVENDER, Color(0.847, 0.757, 1.0), C_TEXT_DARK)
	_style_pill(solve_btn, C_MINT, Color(0.71, 0.92, 0.79), Color(0.086, 0.165, 0.122))
	_style_pill(open_tasks_btn, C_PLUM_SOFT, Color(0.31, 0.25, 0.43), C_TEXT_LIGHT)
	_style_pill(add_task_btn, C_LAVENDER, Color(0.847, 0.757, 1.0), C_TEXT_DARK)
	_style_pill(later_btn, C_PLUM_SOFT, Color(0.31, 0.25, 0.43), C_TEXT_LIGHT)
