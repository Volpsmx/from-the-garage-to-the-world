class_name WorldLayout
extends RefCounted

const ROOM_SIZE := Vector2(640, 360)
const WALK_RECT := Rect2(72, 128, 463, 186)
const PLAYER_SPAWN := Vector2(250, 238)

const PROPS := {
	"drums": {"size": Vector2(86, 72), "origin": Vector2(43, 65), "foot": Rect2(-26, -26, 52, 26), "solid": true},
	"amp_stack": {"size": Vector2(46, 68), "origin": Vector2(23, 63), "foot": Rect2(-19, -16, 38, 16), "solid": true},
	"combo_amp": {"size": Vector2(36, 38), "origin": Vector2(18, 34), "foot": Rect2(-14, -9, 28, 9), "solid": true},
	"bass_amp": {"size": Vector2(42, 52), "origin": Vector2(21, 48), "foot": Rect2(-17, -10, 34, 10), "solid": true},
	"guitar_rack": {"size": Vector2(46, 58), "origin": Vector2(23, 53), "foot": Rect2(-14, -5, 28, 5), "solid": true},
	"mic_stand": {"size": Vector2(26, 58), "origin": Vector2(13, 53), "foot": Rect2(-4, -3, 8, 3), "solid": true},
	"synth": {"size": Vector2(74, 48), "origin": Vector2(37, 43), "foot": Rect2(-26, -5, 52, 5), "solid": true},
	"desk": {"size": Vector2(106, 74), "origin": Vector2(53, 67), "foot": Rect2(-46, -16, 92, 16), "solid": true},
	"chair": {"size": Vector2(24, 36), "origin": Vector2(12, 32), "foot": Rect2(-5, -4, 10, 4), "solid": true},
	"sofa": {"size": Vector2(86, 48), "origin": Vector2(43, 43), "foot": Rect2(-38, -14, 76, 14), "solid": true},
	"coffee_table": {"size": Vector2(56, 32), "origin": Vector2(28, 28), "foot": Rect2(-22, -8, 44, 8), "solid": true},
	"vending": {"size": Vector2(38, 64), "origin": Vector2(19, 59), "foot": Rect2(-15, -9, 30, 9), "solid": true},
	"toolchest": {"size": Vector2(38, 44), "origin": Vector2(19, 39), "foot": Rect2(-15, -8, 30, 8), "solid": true},
	"cases": {"size": Vector2(58, 58), "origin": Vector2(29, 53), "foot": Rect2(-24, -10, 48, 10), "solid": true},
	"amp_case": {"size": Vector2(38, 36), "origin": Vector2(19, 31), "foot": Rect2(-15, -8, 30, 8), "solid": true},
	"pedalboard": {"size": Vector2(42, 20), "origin": Vector2(21, 15), "foot": Rect2(0, 0, 0, 0), "solid": false},
	"par_stand": {"size": Vector2(38, 68), "origin": Vector2(19, 63), "foot": Rect2(-3, -3, 6, 3), "solid": true},
	"pa_speaker": {"size": Vector2(32, 66), "origin": Vector2(16, 61), "foot": Rect2(-11, -8, 22, 8), "solid": true},
	"plant": {"size": Vector2(32, 48), "origin": Vector2(16, 43), "foot": Rect2(-6, -4, 12, 4), "solid": true},
	"bin": {"size": Vector2(26, 36), "origin": Vector2(13, 31), "foot": Rect2(-7, -5, 14, 5), "solid": true},
	"boxes": {"size": Vector2(46, 40), "origin": Vector2(23, 35), "foot": Rect2(-18, -7, 36, 7), "solid": true},
}

const PLACEMENTS := [
	["toolchest", 84, 150],
	["desk", 158, 138],
	["chair", 158, 172],
	["vending", 90, 214],
	["sofa", 132, 278],
	["coffee_table", 132, 310],
	["plant", 192, 284],
	["plant", 322, 150],
	["bin", 294, 142],
	["guitar_rack", 330, 198],
	["amp_stack", 430, 150],
	["drums", 496, 186],
	["combo_amp", 430, 194],
	["mic_stand", 462, 200],
	["pa_speaker", 404, 206],
	["pa_speaker", 528, 238],
	["bass_amp", 302, 262],
	["synth", 360, 262],
	["pedalboard", 424, 262],
	["cases", 508, 300],
	["amp_case", 456, 306],
	["boxes", 204, 310],
]

const INTERACTABLES := [
	["workbench", "Songwriting desk", "Open your songwriting workspace.", 158, 126],
	["vending", "Vending machine", "It eats quarters, but the sodas are cold.", 90, 202],
	["sofa", "Old sofa", "The springs squeak. Perfect for brainstorming.", 132, 266],
	["instruments", "Instrument corner", "Check the instruments you own.", 330, 186],
	["drums", "Used drum kit", "Jamie keeps it alive with duct tape. Still sounds great.", 496, 174],
	["synth", "Synthesizer", "A secondhand analog synth. Riley refuses to let anyone move it.", 360, 250],
	["mic", "Microphone", "Grab the mic and sing.", 462, 204],
	["bandboard", "Band noticeboard", "Manage musicians and look for new members.", 374, 140],
	["exit", "Garage door", "Head out into the neighborhood.", 253, 138],
]

const BAND_NPCS := [
	["jamie", 470, 218],
	["morgan", 300, 280],
	["riley", 362, 229],
]
