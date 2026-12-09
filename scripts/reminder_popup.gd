extends Window

signal extend_task_clicked(task_id: String)
signal solve_task_clicked(task_id: String)
signal open_tasks_clicked()
signal idle_dismissed()

@onready var bg: PanelContainer = $Bg
@onready var portrait: TextureRect = $Bg/VBox/TopRow/Portrait
@onready var headline: Label = $Bg/VBox/TopRow/TextCol/Headline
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
	_apply_style()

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
	headline.add_theme_color_override("font_color", Color(1.0, 0.74, 0.42))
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
	headline.add_theme_color_override("font_color", Color(0.68, 0.94, 0.78))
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
	headline.add_theme_color_override("font_color", Color(1.0, 0.549, 0.776))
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


func _apply_style() -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.114, 0.090, 0.157, 1.0)
	s.border_color = Color(1.0, 0.549, 0.776, 1.0)
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(12)
	bg.add_theme_stylebox_override("panel", s)
