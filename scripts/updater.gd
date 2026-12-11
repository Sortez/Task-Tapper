class_name TaskTapperUpdater
extends Node

signal status_changed(state: Dictionary)

const UPDATE_EXE_USER_PATH := "user://Task-Tapper-update.exe"
const APPLY_SCRIPT_USER_PATH := "user://apply_update.cmd"
const MIN_VALID_EXE_BYTES := 1024 * 1024 # 1 MB sanity check

var _check_req: HTTPRequest
var _download_req: HTTPRequest
var _downloading: bool = false
var _silent_check: bool = true
var _progress_accum: float = 0.0

var state: Dictionary = {
	"status": "idle",
	"current_version": TaskTapperData.APP_VERSION,
	"latest_version": "",
	"download_url": "",
	"release_url": "https://github.com/%s/releases/latest" % TaskTapperData.GITHUB_REPO,
	"progress": 0.0,
	"message": "Current version: v%s" % TaskTapperData.APP_VERSION,
}


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return

	_check_req = HTTPRequest.new()
	_check_req.use_threads = true
	_check_req.timeout = 12.0
	add_child(_check_req)
	_check_req.request_completed.connect(_on_check_completed)

	_download_req = HTTPRequest.new()
	_download_req.use_threads = true
	_download_req.timeout = 180.0
	add_child(_download_req)
	_download_req.request_completed.connect(_on_download_completed)

	# Clean up any leftover temp files from a previous successful update
	var abs_update := ProjectSettings.globalize_path(UPDATE_EXE_USER_PATH)
	if FileAccess.file_exists(abs_update):
		DirAccess.remove_absolute(abs_update)

	# Silent background check 3 seconds after startup
	var timer := get_tree().create_timer(3.0)
	timer.timeout.connect(func(): check_for_updates(true))


func _process(delta: float) -> void:
	if not _downloading or _download_req == null:
		return
	_progress_accum += delta
	if _progress_accum < 0.2:
		return
	_progress_accum = 0.0
	var got := _download_req.get_downloaded_bytes()
	var total := _download_req.get_body_size()
	if total > 0:
		var pct := clampf(float(got) / float(total), 0.0, 1.0)
		state["progress"] = pct
		state["message"] = "Downloading v%s... %d%%" % [state["latest_version"], int(round(pct * 100.0))]
	else:
		var mb := float(got) / (1024.0 * 1024.0)
		state["message"] = "Downloading v%s... %.1f MB" % [state["latest_version"], mb]
	status_changed.emit(state.duplicate(true))


func get_state() -> Dictionary:
	return state.duplicate(true)


func check_for_updates(silent: bool = false) -> void:
	if DisplayServer.get_name() == "headless" or _check_req == null:
		return
	if state["status"] == "checking" or _downloading:
		return

	_silent_check = silent
	if not silent:
		state["status"] = "checking"
		state["message"] = "Checking GitHub for updates..."
		status_changed.emit(state.duplicate(true))

	var url := "https://api.github.com/repos/%s/releases/latest" % TaskTapperData.GITHUB_REPO
	var headers := PackedStringArray([
		"User-Agent: Task-Tapper/%s" % TaskTapperData.APP_VERSION,
		"Accept: application/vnd.github+json",
	])
	var err := _check_req.request(url, headers)
	if err != OK and not silent:
		state["status"] = "error"
		state["message"] = "Could not start update check (err %d)." % err
		status_changed.emit(state.duplicate(true))


func start_update() -> void:
	if DisplayServer.get_name() == "headless" or _downloading:
		return

	var release_url: String = str(state.get("release_url", ""))
	var download_url: String = str(state.get("download_url", ""))

	# In Godot Editor or if no .exe asset is attached, open the release page in browser
	if OS.has_feature("editor") or download_url.is_empty():
		if not release_url.is_empty():
			OS.shell_open(release_url)
		return

	var abs_target := ProjectSettings.globalize_path(UPDATE_EXE_USER_PATH)
	if FileAccess.file_exists(abs_target):
		DirAccess.remove_absolute(abs_target)

	_download_req.download_file = abs_target
	var headers := PackedStringArray([
		"User-Agent: Task-Tapper/%s" % TaskTapperData.APP_VERSION,
		"Accept: application/octet-stream",
	])
	var err := _download_req.request(download_url, headers)
	if err != OK:
		state["status"] = "error"
		state["message"] = "Failed to start download (err %d)." % err
		status_changed.emit(state.duplicate(true))
		return

	_downloading = true
	_progress_accum = 0.0
	state["status"] = "downloading"
	state["progress"] = 0.0
	state["message"] = "Downloading v%s..." % state["latest_version"]
	status_changed.emit(state.duplicate(true))


func _on_check_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		if not _silent_check:
			state["status"] = "error"
			state["message"] = "Could not reach GitHub (offline or network error)."
			status_changed.emit(state.duplicate(true))
		return

	if response_code == 404:
		state["status"] = "up_to_date"
		state["message"] = "Up to date (v%s)" % TaskTapperData.APP_VERSION
		if not _silent_check:
			status_changed.emit(state.duplicate(true))
		return

	if response_code != 200:
		if not _silent_check:
			state["status"] = "error"
			state["message"] = "GitHub returned HTTP %d." % response_code
			status_changed.emit(state.duplicate(true))
		return

	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if not (parsed is Dictionary):
		if not _silent_check:
			state["status"] = "error"
			state["message"] = "Invalid release response from GitHub."
			status_changed.emit(state.duplicate(true))
		return

	var tag_name: String = str(parsed.get("tag_name", "")).strip_edges()
	var clean_ver: String = tag_name.trim_prefix("v").trim_prefix("V")
	var html_url: String = str(parsed.get("html_url", state["release_url"]))
	var exe_url := ""
	var assets = parsed.get("assets", [])
	if assets is Array:
		for asset in assets:
			if asset is Dictionary:
				var aname: String = str(asset.get("name", "")).to_lower()
				if aname.ends_with(".exe"):
					exe_url = str(asset.get("browser_download_url", ""))
					if aname == "task-tapper.exe":
						break

	state["latest_version"] = clean_ver
	state["release_url"] = html_url
	state["download_url"] = exe_url

	if not clean_ver.is_empty() and TaskTapperData.is_newer_version(clean_ver, TaskTapperData.APP_VERSION):
		state["status"] = "update_available"
		state["message"] = "Update available: v%s (you have v%s)" % [clean_ver, TaskTapperData.APP_VERSION]
		status_changed.emit(state.duplicate(true))
	else:
		state["status"] = "up_to_date"
		state["message"] = "You're up to date (v%s)" % TaskTapperData.APP_VERSION
		if not _silent_check:
			status_changed.emit(state.duplicate(true))


func _on_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_downloading = false
	var abs_update := ProjectSettings.globalize_path(UPDATE_EXE_USER_PATH)

	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		if FileAccess.file_exists(abs_update):
			DirAccess.remove_absolute(abs_update)
		state["status"] = "error"
		state["message"] = "Download failed (HTTP %d). Try again or download from GitHub." % response_code
		status_changed.emit(state.duplicate(true))
		return

	var f := FileAccess.open(abs_update, FileAccess.READ)
	var file_size: int = f.get_length() if f != null else 0
	if f != null:
		f.close()
	if file_size < MIN_VALID_EXE_BYTES:
		DirAccess.remove_absolute(abs_update)
		state["status"] = "error"
		state["message"] = "Downloaded file looks incomplete. Please download from GitHub."
		status_changed.emit(state.duplicate(true))
		return

	state["status"] = "installing"
	state["progress"] = 1.0
	state["message"] = "Installing v%s and restarting..." % state["latest_version"]
	status_changed.emit(state.duplicate(true))

	_apply_and_restart(abs_update)


func _apply_and_restart(abs_update: String) -> void:
	var current_exe := OS.get_executable_path().replace("/", "\\")
	var update_exe := abs_update.replace("/", "\\")
	var script_path := ProjectSettings.globalize_path(APPLY_SCRIPT_USER_PATH).replace("/", "\\")
	var pid := OS.get_process_id()

	var lines := PackedStringArray([
		"@echo off",
		"setlocal",
		"set \"PID=%d\"" % pid,
		"set \"SRC=%s\"" % update_exe,
		"set \"DST=%s\"" % current_exe,
		":waitloop",
		"tasklist /FI \"PID eq %PID%\" 2>nul | find \"%PID%\" >nul",
		"if not errorlevel 1 (",
		"    timeout /t 1 /nobreak >nul",
		"    goto waitloop",
		")",
		"set /a TRIES=0",
		":moveloop",
		"move /Y \"%SRC%\" \"%DST%\" >nul 2>&1",
		"if errorlevel 1 (",
		"    set /a TRIES+=1",
		"    if %TRIES% LSS 15 (",
		"        timeout /t 1 /nobreak >nul",
		"        goto moveloop",
		"    )",
		"    goto done",
		")",
		"start \"\" \"%DST%\"",
		":done",
		"del \"%~f0\" >nul 2>&1",
	])

	var sf := FileAccess.open(script_path, FileAccess.WRITE)
	if sf == null:
		state["status"] = "error"
		state["message"] = "Could not create updater script. Please download from GitHub."
		status_changed.emit(state.duplicate(true))
		return
	sf.store_string("\r\n".join(lines) + "\r\n")
	sf.close()

	OS.create_process("cmd.exe", ["/c", script_path], false)
	get_tree().quit()
