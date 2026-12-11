class_name TaskTapperData
extends RefCounted

const APP_VERSION := "1.0.0"
const GITHUB_REPO := "Sortez/Task-Tapper"

const COSTUME_ORDER := ["classic", "dino", "spiderman"]

const COSTUMES := {
	"classic": {
		"label": "Classic Kuromi",
		"subtitle": "Black jester hood & pink skull",
		"idle": preload("res://assets/kuromi_idle.png"),
		"right": preload("res://assets/kuromi_right_hit.png"),
		"left": preload("res://assets/kuromi_left_hit.png"),
		"default_deco": "kuromi_pink",
		"default_keyboard": "default",
		"unlock_taps": 0,
	},
	"dino": {
		"label": "Green Dinosaur",
		"subtitle": "Cozy pastel dino onesie",
		"idle": preload("res://assets/kuromi_dino_idle.png"),
		"right": preload("res://assets/kuromi_dino_right_hit.png"),
		"left": preload("res://assets/kuromi_dino_left_hit.png"),
		"default_deco": "dino_lime",
		"default_keyboard": "dino",
		"unlock_taps": 10000,
	},
	"spiderman": {
		"label": "Spider-Man",
		"subtitle": "Red & blue webbed hero suit",
		"idle": preload("res://assets/kuromi_spidey_idle.png"),
		"right": preload("res://assets/kuromi_spidey_right_hit.png"),
		"left": preload("res://assets/kuromi_spidey_left_hit.png"),
		"default_deco": "spidey_red",
		"default_keyboard": "spiderman",
		"unlock_taps": 20000,
	},
}

const KEYBOARD_SKIN_ORDER := ["default", "dino", "spiderman"]

const KEYBOARD_SKINS := {
	"match_costume": {
		"label": "Match Costume",
		"subtitle": "Adapts to your active outfit",
		"texture": preload("res://assets/keyboard_classic.png"),
		"unlock_taps": 0,
	},
	"default": {
		"label": "Classic Black & Pink",
		"subtitle": "Compact mechanical keys with pink & lavender accents",
		"texture": preload("res://assets/keyboard_classic.png"),
		"unlock_taps": 0,
	},
	"dino": {
		"label": "Dino Forest & Lime",
		"subtitle": "Forest green frame with pastel lime & sage keys",
		"texture": preload("res://assets/keyboard_dino.png"),
		"unlock_taps": 10000,
	},
	"spiderman": {
		"label": "Spidey Red & Blue",
		"subtitle": "Hero navy deck with crimson red & cobalt blue keys",
		"texture": preload("res://assets/keyboard_spidey.png"),
		"unlock_taps": 20000,
	},
}

const COUNTER_DECO_ORDER := [
	"match_costume",
	"kuromi_pink",
	"dino_lime",
	"spidey_red",
	"lavender_dream",
	"midnight_gold",
	"cozy_cream",
]

const COUNTER_DECORATIONS := {
	"match_costume": {
		"label": "Match Costume",
		"subtitle": "Adapts to your active outfit",
		"bg": Color(0.118, 0.094, 0.157, 0.93),
		"border": Color(1.0, 0.549, 0.776, 1.0),
		"shadow": Color(0.071, 0.051, 0.102, 0.95),
		"text": Color(1.0, 0.910, 0.957, 1.0),
		"outline": Color(0.169, 0.106, 0.220, 1.0),
	},
	"kuromi_pink": {
		"label": "Kuromi Pink",
		"subtitle": "Plum fill & pastel pink outline",
		"bg": Color(0.118, 0.094, 0.157, 0.93),
		"border": Color(1.0, 0.549, 0.776, 1.0),
		"shadow": Color(0.071, 0.051, 0.102, 0.95),
		"text": Color(1.0, 0.910, 0.957, 1.0),
		"outline": Color(0.169, 0.106, 0.220, 1.0),
	},
	"dino_lime": {
		"label": "Dino Lime",
		"subtitle": "Forest green & bright lime border",
		"bg": Color(0.133, 0.290, 0.173, 0.93),
		"border": Color(0.773, 0.933, 0.463, 1.0),
		"shadow": Color(0.078, 0.180, 0.106, 0.95),
		"text": Color(0.957, 1.0, 0.863, 1.0),
		"outline": Color(0.094, 0.220, 0.125, 1.0),
	},
	"spidey_red": {
		"label": "Spidey Red",
		"subtitle": "Hero navy & vibrant red border",
		"bg": Color(0.078, 0.149, 0.310, 0.94),
		"border": Color(0.910, 0.137, 0.180, 1.0),
		"shadow": Color(0.043, 0.067, 0.141, 0.95),
		"text": Color(1.0, 1.0, 1.0, 1.0),
		"outline": Color(0.102, 0.039, 0.063, 1.0),
	},
	"lavender_dream": {
		"label": "Lavender Dream",
		"subtitle": "Twilight indigo & soft lilac rim",
		"bg": Color(0.114, 0.094, 0.200, 0.93),
		"border": Color(0.761, 0.651, 1.0, 1.0),
		"shadow": Color(0.067, 0.051, 0.125, 0.95),
		"text": Color(0.949, 0.922, 1.0, 1.0),
		"outline": Color(0.149, 0.110, 0.251, 1.0),
	},
	"midnight_gold": {
		"label": "Midnight Gold",
		"subtitle": "Obsidian slate & warm gold trim",
		"bg": Color(0.098, 0.086, 0.122, 0.94),
		"border": Color(0.961, 0.769, 0.412, 1.0),
		"shadow": Color(0.051, 0.043, 0.071, 0.95),
		"text": Color(1.0, 0.957, 0.859, 1.0),
		"outline": Color(0.157, 0.118, 0.051, 1.0),
	},
	"cozy_cream": {
		"label": "Cozy Cream",
		"subtitle": "Soft cream pill & cocoa outline",
		"bg": Color(1.0, 0.961, 0.976, 0.95),
		"border": Color(0.298, 0.227, 0.361, 1.0),
		"shadow": Color(0.149, 0.106, 0.188, 0.55),
		"text": Color(0.173, 0.122, 0.220, 1.0),
		"outline": Color(1.0, 0.961, 0.976, 0.0),
	},
}


static func get_costume_unlock_taps(costume_id: String) -> int:
	var c: Dictionary = COSTUMES.get(costume_id, COSTUMES["classic"])
	return int(c.get("unlock_taps", 0))


static func is_costume_unlocked(costume_id: String, tap_count: int) -> bool:
	return tap_count >= get_costume_unlock_taps(costume_id)


static func get_keyboard_unlock_taps(kb_id: String) -> int:
	var kb: Dictionary = KEYBOARD_SKINS.get(kb_id, KEYBOARD_SKINS["default"])
	return int(kb.get("unlock_taps", 0))


static func is_keyboard_unlocked(kb_id: String, tap_count: int) -> bool:
	return tap_count >= get_keyboard_unlock_taps(kb_id)


static func count_unlocked_skins(tap_count: int) -> int:
	var n := 0
	for cid in COSTUME_ORDER:
		if is_costume_unlocked(str(cid), tap_count):
			n += 1
	for kid in KEYBOARD_SKIN_ORDER:
		if is_keyboard_unlocked(str(kid), tap_count):
			n += 1
	return n


static func resolve_keyboard_skin(costume_id: String, keyboard_skin_id: String) -> Dictionary:
	if keyboard_skin_id == "match_costume" or not KEYBOARD_SKINS.has(keyboard_skin_id):
		var c: Dictionary = COSTUMES.get(costume_id, COSTUMES["classic"])
		var matched_id: String = str(c.get("default_keyboard", "default"))
		return KEYBOARD_SKINS.get(matched_id, KEYBOARD_SKINS["default"])
	return KEYBOARD_SKINS[keyboard_skin_id]


static func resolve_deco(costume_id: String, deco_id: String) -> Dictionary:
	if deco_id == "match_costume" or not COUNTER_DECORATIONS.has(deco_id):
		var c: Dictionary = COSTUMES.get(costume_id, COSTUMES["classic"])
		var matched_id: String = c.get("default_deco", "kuromi_pink")
		return COUNTER_DECORATIONS.get(matched_id, COUNTER_DECORATIONS["kuromi_pink"])
	return COUNTER_DECORATIONS[deco_id]


static func apply_counter_badge_style(
	badge: PanelContainer,
	label: Label,
	costume_id: String,
	deco_id: String,
	scale_size: int,
	paused: bool
) -> void:
	var palette := resolve_deco(costume_id, deco_id)
	var font_sz := 8 if scale_size < 200 else (11 if scale_size < 350 else 15)
	var border_w := 2 if scale_size < 350 else 3
	var pad_x := 5.0 if scale_size < 200 else (7.0 if scale_size < 350 else 10.0)
	var pad_y := 1.0 if scale_size < 200 else (2.0 if scale_size < 350 else 3.0)

	var style := StyleBoxFlat.new()
	style.bg_color = palette["bg"]
	style.border_color = Color(0.961, 0.678, 0.322, 1.0) if paused else palette["border"]
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(6)
	style.shadow_color = palette["shadow"]
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 1)
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	badge.add_theme_stylebox_override("panel", style)
	badge.modulate = Color(1.0, 1.0, 1.0, 0.85) if paused else Color.WHITE

	label.add_theme_font_size_override("font_size", font_sz)
	label.add_theme_color_override("font_color", palette["text"])
	label.add_theme_color_override("font_outline_color", palette["outline"])
	label.add_theme_constant_override("outline_size", 2 if palette["outline"].a > 0.01 else 0)


static func is_newer_version(remote_tag: String, local_version: String) -> bool:
	var r_clean := remote_tag.strip_edges().trim_prefix("v").trim_prefix("V")
	var l_clean := local_version.strip_edges().trim_prefix("v").trim_prefix("V")
	var r_parts := r_clean.split(".")
	var l_parts := l_clean.split(".")
	var max_len := maxi(r_parts.size(), l_parts.size())
	for i in range(max_len):
		var rv := int(r_parts[i]) if i < r_parts.size() else 0
		var lv := int(l_parts[i]) if i < l_parts.size() else 0
		if rv > lv:
			return true
		if rv < lv:
			return false
	return false


static func format_count(n: int) -> String:
	var s := str(maxi(n, 0))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return out


static func format_duration(seconds: float) -> String:
	var total := maxi(int(ceil(seconds)), 0)
	var hrs := total / 3600
	var mins := (total % 3600) / 60
	var secs := total % 60
	if hrs > 0:
		return "%dh %02dm" % [hrs, mins]
	return "%02d:%02d" % [mins, secs]
