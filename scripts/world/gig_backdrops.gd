class_name GigBackdrops
extends RefCounted

const W := 427
const H := 240
const STAGE_BACK := 96
const STAGE_LIP := 152

static func c(hex: String) -> Color:
	return Color(hex)

static func r(ci: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), col)

static func bands(ci: CanvasItem, y0: float, y1: float, top: Color, bottom: Color, steps := 10) -> void:
	var h := (y1 - y0) / float(steps)
	for i in steps:
		r(ci, 0, y0 + i * h, W, ceilf(h) + 1.0, top.lerp(bottom, float(i) / float(maxi(1, steps - 1))))

static func planks(ci: CanvasItem, y0: float, y1: float, base: Color, seam: Color, step := 7.0) -> void:
	r(ci, 0, y0, W, y1 - y0, base)
	var y := y0 + step
	var n := 0
	while y < y1:
		r(ci, 0, y, W, 1, seam)
		var x := 9.0 + float((n * 37) % 41)
		while x < W:
			r(ci, x, y - step + 1.0, 1, step - 1.0, seam)
			x += 58.0 + float((n * 13) % 17)
		y += step
		n += 1

static func lip(ci: CanvasItem, col: Color, edge: Color) -> void:
	r(ci, 0, STAGE_LIP, W, 6, col)
	r(ci, 0, STAGE_LIP, W, 1, edge)
	r(ci, 0, STAGE_LIP + 6, W, 2, Color(0, 0, 0, 0.45))

static func speaker(ci: CanvasItem, x: float, y: float, w: float, h: float, body := Color("16121f"), cone := Color("2c2840")) -> void:
	r(ci, x, y, w, h, body)
	r(ci, x, y, w, 1, Color(1, 1, 1, 0.12))
	r(ci, x + w - 1, y, 1, h, Color(0, 0, 0, 0.4))
	var rows := maxi(1, int(h / 24.0))
	for i in rows:
		var cy := y + (i + 0.5) * h / float(rows)
		ci.draw_circle(Vector2(x + w * 0.5, cy), minf(w, h / float(rows)) * 0.32, cone)
		ci.draw_circle(Vector2(x + w * 0.5, cy), minf(w, h / float(rows)) * 0.12, Color("0a0810"))

static func truss(ci: CanvasItem, x0: float, x1: float, y: float, col := Color("3a3a48")) -> void:
	r(ci, x0, y, x1 - x0, 2, col)
	r(ci, x0, y + 8, x1 - x0, 2, col)
	var x := x0
	var up := true
	while x < x1 - 6.0:
		ci.draw_line(Vector2(x, y + 2 if up else y + 8), Vector2(x + 6, y + 8 if up else y + 2), col, 1.0)
		x += 6.0
		up = not up

static func par_can(ci: CanvasItem, x: float, y: float, col: Color) -> void:
	r(ci, x - 3, y, 6, 5, Color("15131c"))
	r(ci, x - 2, y + 5, 4, 2, col)

static func string_lights(ci: CanvasItem, y: float, sag: float, period: float, cols: Array) -> void:
	var x := 0.0
	var prev := Vector2(0, y)
	var i := 0
	while x <= W + period:
		var t := fmod(x, period) / period
		var py := y + sag * 4.0 * t * (1.0 - t)
		var p := Vector2(x, py)
		ci.draw_line(prev, p, Color("1a1620"), 1.0)
		prev = p
		x += 3.0
	i = 0
	x = period * 0.5
	while x < W:
		var t2 := fmod(x, period) / period
		var py2 := y + sag * 4.0 * t2 * (1.0 - t2)
		r(ci, x - 1, py2 + 1, 2, 3, cols[i % cols.size()])
		i += 1
		x += period * 0.25

static func bulbs(theme: String) -> Array:
	var out: Array = []
	var cfg := {"empty_lot": [30.0, 5.0, 85.0], "house_party": [18.0, 6.0, 26.0], "wedding": [24.0, 8.0, 20.0], "cantina": [30.0, 5.0, 14.0]}
	if not cfg.has(theme):
		return out
	var period: float = cfg[theme][0]
	var sag: float = cfg[theme][1]
	var y: float = cfg[theme][2]
	var x := period * 0.5
	while x < W:
		var t := fmod(x, period) / period
		out.append(Vector2(x, y + sag * 4.0 * t * (1.0 - t) + 2.0))
		x += period * 0.25
	return out

static func draw(ci: CanvasItem, theme: String, accent: Color) -> void:
	match theme:
		"empty_lot": _lot(ci)
		"house_party": _house(ci)
		"dive_bar": _dive(ci, accent)
		"cantina": _cantina(ci)
		"wedding": _wedding(ci)
		"indie_club": _club(ci, accent)
		"festival_local": _festival(ci, accent)
		"theater": _theater(ci)
		"stadium": _stadium(ci, accent)
		_: _lot(ci)

static func _lot(ci: CanvasItem) -> void:
	bands(ci, 0, 70, c("2a1f4a"), c("d8744a"), 12)
	r(ci, 340, 18, 16, 16, c("f4d08a"))
	r(ci, 342, 16, 12, 20, c("f4d08a"))
	var xs := [0, 40, 96, 150, 210, 262, 320, 380]
	var hs := [34, 52, 30, 44, 26, 48, 36, 42]
	for i in xs.size():
		r(ci, xs[i], 72 - hs[i], 34 + (i % 3) * 8, hs[i] + 2, c("1a1230"))
		for wy in range(76 - hs[i], 70, 7):
			if (wy + xs[i]) % 3 != 0:
				r(ci, xs[i] + 5, wy, 3, 3, c("f0b04a"))
	r(ci, 0, 62, W, 34, c("2e2a3c"))
	for gx in range(0, W, 4):
		ci.draw_line(Vector2(gx, 62), Vector2(gx + 30, 96), Color(0.55, 0.55, 0.65, 0.35), 1.0)
		ci.draw_line(Vector2(gx + 30, 62), Vector2(gx, 96), Color(0.55, 0.55, 0.65, 0.35), 1.0)
	for px in range(10, W, 70):
		r(ci, px, 56, 3, 44, c("55546a"))
	r(ci, 40, 70, 46, 8, c("ff3cb8")); r(ci, 44, 72, 38, 4, c("2e2a3c"))
	r(ci, 300, 72, 40, 7, c("7ae8ff"))
	r(ci, 90, 28, 247, 62, c("22301f"))
	r(ci, 90, 28, 247, 3, c("172015"))
	for gx in range(94, 337, 30):
		r(ci, gx, 28, 3, 3, c("c8c0a0"))
	r(ci, 90, 84, 247, 6, c("172015"))
	planks(ci, STAGE_BACK, STAGE_LIP, c("7a5532"), c("4a3220"), 8.0)
	r(ci, 0, STAGE_BACK, 90, STAGE_LIP - STAGE_BACK, c("6a5a46"))
	r(ci, 337, STAGE_BACK, 90, STAGE_LIP - STAGE_BACK, c("6a5a46"))
	lip(ci, c("5a3c22"), c("a07848"))
	r(ci, 22, 104, 34, 22, c("b83a2a")); r(ci, 22, 104, 34, 3, c("e06a4a")); r(ci, 26, 126, 4, 3, c("111"))
	r(ci, 48, 126, 4, 3, c("111")); r(ci, 28, 98, 14, 6, c("3a3a3a"))
	r(ci, 372, 118, 10, 14, c("c8a020")); r(ci, 384, 120, 9, 12, c("b83a2a"))
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("5a4636"))
	for i in 90:
		var dx := (i * 53) % W
		var dy := STAGE_LIP + 12 + (i * 29) % (H - STAGE_LIP - 12)
		r(ci, dx, dy, 3, 1, c("6c5644") if i % 2 == 0 else c("46362a"))
	_dog(ci, 28, 206); _dog(ci, 388, 198)

static func _dog(ci: CanvasItem, x: float, y: float) -> void:
	r(ci, x, y, 9, 4, c("8a6a44")); r(ci, x + 8, y - 2, 4, 4, c("8a6a44"))
	r(ci, x + 12, y, 2, 1, c("2a1c10")); r(ci, x, y - 2, 2, 2, c("6a4a2a"))
	r(ci, x + 1, y + 4, 1, 2, c("6a4a2a")); r(ci, x + 7, y + 4, 1, 2, c("6a4a2a"))

static func _house(ci: CanvasItem) -> void:
	r(ci, 0, 0, W, STAGE_BACK, c("5b3b5e"))
	for x in range(0, W, 10):
		r(ci, x, 0, 5, STAGE_BACK, c("6a456c"))
	r(ci, 0, 84, W, 12, c("3a2440"))
	r(ci, 40, 22, 56, 44, c("e8d8b8")); r(ci, 44, 26, 48, 36, c("141a3a"))
	r(ci, 67, 26, 2, 36, c("e8d8b8")); r(ci, 44, 43, 48, 2, c("e8d8b8"))
	for s in [[50, 30], [78, 34], [58, 52], [84, 56], [72, 48]]:
		r(ci, s[0], s[1], 1, 1, c("fff"))
	r(ci, 140, 20, 24, 32, c("ff3cb8")); r(ci, 144, 24, 16, 16, c("141022")); r(ci, 144, 44, 16, 3, c("fff"))
	r(ci, 262, 24, 28, 22, c("7ae8ff")); r(ci, 266, 28, 20, 14, c("141022"))
	r(ci, 300, 18, 20, 30, c("f0b820")); r(ci, 304, 22, 12, 12, c("3a2440"))
	r(ci, 330, 52, 72, 4, c("2a1a2c"))
	r(ci, 340, 36, 10, 16, c("b86a3a")); r(ci, 336, 24, 18, 14, c("3a9a4a")); r(ci, 342, 20, 8, 8, c("4ab85a"))
	r(ci, 366, 40, 12, 12, c("15101a")); r(ci, 384, 40, 12, 12, c("15101a"))
	r(ci, 4, 64, 78, 26, c("6a2a2a")); r(ci, 4, 58, 78, 10, c("8a3a3a")); r(ci, 0, 62, 8, 28, c("7a3030")); r(ci, 78, 62, 8, 28, c("7a3030"))
	r(ci, 34, 66, 2, 22, c("4a1a1a")); r(ci, 56, 66, 2, 22, c("4a1a1a"))
	planks(ci, STAGE_BACK, STAGE_LIP, c("8a6a48"), c("6a4c30"), 8.0)
	r(ci, 70, STAGE_BACK + 6, 287, STAGE_LIP - STAGE_BACK - 12, c("a23a5a"))
	r(ci, 74, STAGE_BACK + 10, 279, STAGE_LIP - STAGE_BACK - 20, c("c25a78"))
	for x in range(80, 350, 12):
		r(ci, x, STAGE_BACK + 14, 6, 2, c("f0d8a8")); r(ci, x + 6, STAGE_LIP - 18, 6, 2, c("f0d8a8"))
	lip(ci, c("5a3c22"), c("a07848"))
	planks(ci, STAGE_LIP + 8, H, c("6a4c32"), c("3e2a1c"), 9.0)
	r(ci, 30, 226, 4, 6, c("c83a3a")); r(ci, 38, 230, 4, 6, c("c8a020")); r(ci, 380, 224, 22, 3, c("c8a878")); r(ci, 380, 220, 22, 4, c("e8d8b8"))

static func _dive(ci: CanvasItem, accent: Color) -> void:
	r(ci, 0, 0, W, STAGE_BACK, c("2a1418"))
	for y in range(0, STAGE_BACK, 8):
		for x in range(-(y / 8 % 2) * 8, W, 16):
			r(ci, x, y, 15, 7, c("4a2024") if (x / 16 + y / 8) % 3 != 0 else c("3a181c"))
	r(ci, 0, 84, W, 12, c("14090c"))
	r(ci, 150, 18, 128, 40, c("1a0a0e"))
	ci.draw_rect(Rect2(152, 20, 124, 36), accent.lightened(0.1), false, 2.0)
	ci.draw_rect(Rect2(156, 24, 116, 28), Color(1, 0.3, 0.3, 0.35), false, 1.0)
	var nx := 168.0
	for letter in ["B", "A", "R"]:
		_neon_letter(ci, letter, nx, 28, Color("ff5a5a"))
		nx += 30.0
	r(ci, 20, 44, 96, 3, c("5a3a22"))
	for i in 11:
		var bc: Color = [c("2a9a5a"), c("c8802a"), c("3a6ac8"), c("c83a5a"), c("e8d8b8")][i % 5]
		r(ci, 24 + i * 8, 32, 4, 12, bc); r(ci, 25 + i * 8, 28, 2, 5, bc)
	r(ci, 300, 44, 100, 3, c("5a3a22"))
	for i in 12:
		var bc2: Color = [c("c8802a"), c("2a9a5a"), c("e8d8b8"), c("c83a5a")][i % 4]
		r(ci, 304 + i * 8, 32, 4, 12, bc2); r(ci, 305 + i * 8, 28, 2, 5, bc2)
	r(ci, 320, 64, 107, 4, c("6a4428")); r(ci, 320, 68, 107, 26, c("3a2216"))
	for sx in [332, 360, 388]:
		r(ci, sx, 78, 9, 3, c("a02a2a")); r(ci, sx + 4, 81, 1, 12, c("2a2a2a"))
	planks(ci, STAGE_BACK, STAGE_LIP, c("3a2a24"), c("20150f"), 8.0)
	r(ci, 0, STAGE_BACK, 6, STAGE_LIP - STAGE_BACK, c("14090c"))
	lip(ci, c("20120e"), accent)
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("201418"))
	for y in range(STAGE_LIP + 8, H, 12):
		for x in range(((y / 12) % 2) * 12, W, 24):
			r(ci, x, y, 12, 12, c("2c1c22"))
	for tx in [14, 395]:
		r(ci, tx, 200, 18, 4, c("5a3a22")); r(ci, tx + 8, 204, 2, 14, c("3a2a1a")); r(ci, tx + 8, 196, 2, 4, c("f0b030"))

static func _neon_letter(ci: CanvasItem, ch: String, x: float, y: float, col: Color) -> void:
	var s := 18.0
	var w := 14.0
	match ch:
		"B":
			ci.draw_rect(Rect2(x, y, w - 2, s * 0.5), col, false, 2.0)
			ci.draw_rect(Rect2(x, y + s * 0.5, w, s * 0.5), col, false, 2.0)
		"A":
			ci.draw_line(Vector2(x, y + s), Vector2(x + w * 0.5, y), col, 2.0)
			ci.draw_line(Vector2(x + w * 0.5, y), Vector2(x + w, y + s), col, 2.0)
			ci.draw_line(Vector2(x + 3, y + s * 0.65), Vector2(x + w - 3, y + s * 0.65), col, 2.0)
		"R":
			ci.draw_rect(Rect2(x, y, w - 1, s * 0.5), col, false, 2.0)
			ci.draw_line(Vector2(x + 1, y), Vector2(x + 1, y + s), col, 2.0)
			ci.draw_line(Vector2(x + 4, y + s * 0.5), Vector2(x + w, y + s), col, 2.0)

static func _cantina(ci: CanvasItem) -> void:
	r(ci, 0, 0, W, STAGE_BACK, c("c28a52"))
	for i in 40:
		r(ci, (i * 67) % W, (i * 41) % STAGE_BACK, 6, 2, c("b07844"))
	r(ci, 0, 62, W, 34, c("2e6a6a"))
	r(ci, 0, 62, W, 2, c("e8d8b0"))
	r(ci, 138, 14, 150, 52, c("5a3418")); r(ci, 142, 18, 142, 44, c("a8c8d0"))
	for i in 7:
		r(ci, 150 + i * 19, 30, 6, 18, [c("2a9a5a"), c("c8802a"), c("e8d8b8"), c("c83a5a")][i % 4])
		r(ci, 151 + i * 19, 26, 4, 5, [c("2a9a5a"), c("c8802a"), c("e8d8b8"), c("c83a5a")][i % 4])
	r(ci, 142, 48, 142, 3, c("5a3418"))
	for k in 6:
		ci.draw_line(Vector2(150 + k * 22, 20), Vector2(160 + k * 22, 60), Color(1, 1, 1, 0.25), 1.0)
	var cols := [c("ff3cb8"), c("f0b820"), c("3acb6a"), c("7a6aff"), c("ff7a3a")]
	for i in 21:
		var px := 4 + i * 20
		var py := 6 + int(3.0 * sin(i * 0.9))
		r(ci, px - 9, py, 18, 1, c("3a2a1a"))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(px - 8, py + 1), Vector2(px + 8, py + 1), Vector2(px + 8, py + 14), Vector2(px, py + 18), Vector2(px - 8, py + 14)]), cols[i % cols.size()])
		r(ci, px - 2, py + 5, 4, 4, Color(0, 0, 0, 0.18))
	r(ci, 0, 66, 56, 30, c("5a3418")); r(ci, 0, 64, 56, 3, c("8a5a2c"))
	ci.draw_circle(Vector2(372, 54), 13, c("8a4a22")); ci.draw_circle(Vector2(372, 54), 4, c("1a0e08")); r(ci, 370, 22, 4, 28, c("6a3a1a"))
	planks(ci, STAGE_BACK, STAGE_LIP, c("a2683a"), c("6a4020"), 8.0)
	lip(ci, c("6a4020"), c("e0a860"))
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("a8502a"))
	for y in range(STAGE_LIP + 8, H, 14):
		r(ci, 0, y, W, 1, c("7a3418"))
		for x in range(((y / 14) % 2) * 14, W, 28):
			r(ci, x, y, 1, 14, c("7a3418"))
	for tx in [10, 396]:
		r(ci, tx, 204, 20, 4, c("e8d8b0")); r(ci, tx + 9, 208, 2, 12, c("3a2a1a"))

static func _wedding(ci: CanvasItem) -> void:
	bands(ci, 0, STAGE_BACK, c("1e2a4a"), c("4a5a7a"), 8)
	for sx in [30, 88, 150, 270, 330, 400, 52, 380]:
		r(ci, sx, 8 + (sx * 7) % 30, 1, 1, c("fff"))
	r(ci, 0, 54, W, 42, c("1a3a24"))
	for x in range(0, W, 6):
		r(ci, x, 50 + (x * 13) % 7, 6, 8, c("245a34"))
	r(ci, 150, 20, 5, 76, c("f0ece0")); r(ci, 272, 20, 5, 76, c("f0ece0"))
	ci.draw_arc(Vector2(213, 50), 63, PI, TAU, 28, c("f0ece0"), 4.0)
	for i in 22:
		var a := PI + float(i) / 21.0 * PI
		var p := Vector2(213 + cos(a) * 63, 50 + sin(a) * 63)
		r(ci, p.x - 3, p.y - 3, 5, 5, [c("ff9ab8"), c("fff"), c("ffd0e0")][i % 3])
	for i in 8:
		r(ci, 146, 30 + i * 8, 6, 6, [c("ff9ab8"), c("fff")][i % 2]); r(ci, 275, 30 + i * 8, 6, 6, [c("fff"), c("ff9ab8")][i % 2])
	r(ci, 40, STAGE_BACK, 347, STAGE_LIP - STAGE_BACK, c("d8d0c0"))
	for y in range(STAGE_BACK, STAGE_LIP, 12):
		for x in range(40 + ((y / 12) % 2) * 12, 387, 24):
			r(ci, x, y, 12, 12, c("a8a090"))
	r(ci, 0, STAGE_BACK, 40, STAGE_LIP - STAGE_BACK, c("3a6a3a")); r(ci, 387, STAGE_BACK, 40, STAGE_LIP - STAGE_BACK, c("3a6a3a"))
	lip(ci, c("8a8478"), c("f0ece0"))
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("2c5a30"))
	for i in 120:
		r(ci, (i * 47) % W, STAGE_LIP + 12 + (i * 31) % (H - STAGE_LIP - 14), 2, 2, c("3a7a3e") if i % 2 else c("24482a"))
	for tx in [24, 386]:
		ci.draw_circle(Vector2(tx + 10, 206), 11, c("f4f0e6")); r(ci, tx + 8, 214, 4, 8, c("c8c0b0"))
		r(ci, tx + 8, 198, 4, 5, c("ff9ab8")); r(ci, tx + 7, 196, 6, 3, c("e8607a"))
	r(ci, 84, 100, 22, 18, c("f4f0e6")); r(ci, 88, 90, 14, 10, c("ffd0e0")); r(ci, 92, 84, 6, 6, c("fff")); r(ci, 94, 80, 2, 4, c("e8607a"))

static func _club(ci: CanvasItem, accent: Color) -> void:
	r(ci, 0, 0, W, STAGE_BACK, c("0e0c14"))
	for y in range(0, STAGE_BACK, 12):
		r(ci, 0, y, W, 1, c("1a1822"))
	for x in range(0, W, 28):
		r(ci, x, 0, 1, STAGE_BACK, c("16141e"))
	r(ci, 20, 50, 70, 22, c("1e1a2a")); r(ci, 24, 54, 30, 6, accent); r(ci, 58, 60, 28, 5, c("7ae8ff")); r(ci, 30, 64, 24, 4, c("f0b820"))
	r(ci, 340, 46, 70, 28, c("1e1a2a")); r(ci, 346, 52, 22, 8, c("ff3c5c")); r(ci, 372, 58, 32, 6, c("3acb9a"))
	r(ci, 150, 34, 128, 40, c("14101e")); ci.draw_rect(Rect2(150, 34, 128, 40), accent, false, 1.0)
	r(ci, 170, 48, 88, 4, accent); r(ci, 188, 58, 52, 3, c("7ae8ff"))
	truss(ci, 24, 403, 8)
	for px in [60, 120, 180, 240, 300, 360]:
		par_can(ci, px, 18, accent)
	speaker(ci, 4, 40, 40, 58); speaker(ci, 383, 40, 40, 58)
	speaker(ci, 4, 100, 40, 48)
	speaker(ci, 383, 100, 40, 48)
	r(ci, 0, STAGE_BACK, W, STAGE_LIP - STAGE_BACK, c("1a1822"))
	for x in range(0, W, 16):
		r(ci, x, STAGE_BACK, 1, STAGE_LIP - STAGE_BACK, c("22202c"))
	lip(ci, c("0e0c14"), accent)
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("16141c"))
	for i in 70:
		r(ci, (i * 59) % W, STAGE_LIP + 12 + (i * 37) % (H - STAGE_LIP - 14), 3, 1, c("22202c"))

static func _festival(ci: CanvasItem, accent: Color) -> void:
	bands(ci, 0, STAGE_BACK, c("3a7ad0"), c("f0b87a"), 12)
	for cx in [50, 190, 330]:
		r(ci, cx, 18 + (cx % 9), 40, 6, Color(1, 1, 1, 0.8)); r(ci, cx + 8, 14 + (cx % 9), 24, 5, Color(1, 1, 1, 0.8))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, 80), Vector2(70, 46), Vector2(140, 82), Vector2(200, 60), Vector2(280, 84), Vector2(350, 50), Vector2(427, 78), Vector2(427, 96), Vector2(0, 96)]), c("3a6a58"))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, 92), Vector2(100, 70), Vector2(220, 90), Vector2(330, 72), Vector2(427, 92), Vector2(427, 96), Vector2(0, 96)]), c("2a5a3a"))
	r(ci, 90, 0, 247, 14, c("2a2a38")); truss(ci, 90, 337, 12)
	r(ci, 128, 28, 171, 62, c("0c0a14")); r(ci, 132, 32, 163, 54, c("1a1030"))
	r(ci, 96, 28, 6, 68, c("2a2a38")); r(ci, 325, 28, 6, 68, c("2a2a38"))
	for px in [120, 180, 247, 307]:
		par_can(ci, px, 26, accent)
	speaker(ci, 32, 40, 40, 56); speaker(ci, 355, 40, 40, 56)
	speaker(ci, 32, 98, 40, 50); speaker(ci, 355, 98, 40, 50)
	for fx in [10, 405]:
		r(ci, fx, 24, 2, 74, c("d8d8e0"))
		for k in 4:
			r(ci, fx + 2, 26 + k * 6, 12, 5, [c("ff3cb8"), c("f0b820"), c("3acb9a"), c("7a6aff")][k])
	planks(ci, STAGE_BACK, STAGE_LIP, c("4a4a5a"), c("2e2e3c"), 8.0)
	lip(ci, c("2e2e3c"), c("e8e8f0"))
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("3a8a3e"))
	for i in 160:
		r(ci, (i * 43) % W, STAGE_LIP + 12 + (i * 23) % (H - STAGE_LIP - 14), 2, 2, c("4aa04a") if i % 2 else c("2c6e30"))
	for tx in [150, 190, 232]:
		ci.draw_colored_polygon(PackedVector2Array([Vector2(tx, 178), Vector2(tx + 12, 168), Vector2(tx + 24, 178)]), [c("ff3c5c"), c("f0b820"), c("3acb9a")][(tx / 40) % 3])

static func _theater(ci: CanvasItem) -> void:
	r(ci, 0, 0, W, STAGE_BACK, c("1a1626"))
	bands(ci, 14, STAGE_BACK, c("2a3a5a"), c("5a6a8a"), 10)
	ci.draw_circle(Vector2(213, 40), 16, c("f0e8c0"))
	ci.draw_circle(Vector2(219, 38), 14, c("3a4a6a"))
	for side in [0, 1]:
		var x0 := 0 if side == 0 else 317
		for i in 27:
			r(ci, x0 + i * 4, 0, 4, STAGE_BACK + 2, c("8a1a2a") if i % 2 == 0 else c("6a1220"))
	r(ci, 100, 0, 227, 2, c("3a0a12"))
	r(ci, 0, 0, W, 18, c("7a1020"))
	for i in 22:
		ci.draw_circle(Vector2(i * 20 + 10, 18), 10, c("7a1020"))
		ci.draw_arc(Vector2(i * 20 + 10, 18), 10, 0, PI, 10, c("e0b040"), 1.0)
	r(ci, 0, 0, W, 3, c("e0b040"))
	r(ci, 0, STAGE_BACK, W, 2, c("e0b040"))
	planks(ci, STAGE_BACK + 2, STAGE_LIP, c("6a4a30"), c("3e2a1a"), 8.0)
	lip(ci, c("3a0a12"), c("e0b040"))
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("2a0e18"))
	r(ci, 192, STAGE_LIP + 8, 44, H - STAGE_LIP - 8, c("4a1424"))
	for row in 4:
		var fy := 186.0 + row * 17.0
		var x := 8.0 + (row % 2) * 10.0
		while x < W - 16.0:
			if absf(x + 10.0 - 213.0) > 24.0:
				r(ci, x, fy - 30.0, 18, 22, c("8a1a2a")); r(ci, x, fy - 30.0, 18, 3, c("a8283a")); r(ci, x + 2, fy - 8.0, 14, 6, c("5a0e1a"))
			x += 22.0

static func _stadium(ci: CanvasItem, accent: Color) -> void:
	bands(ci, 0, STAGE_BACK, c("0a0818"), c("1a1438"), 10)
	for tier in 5:
		var ty := 28.0 + tier * 13.0
		r(ci, 0, ty, W, 12, c("14102a") if tier % 2 == 0 else c("1c1638"))
		for i in 100:
			var fx := float((i * 41 + tier * 17) % W)
			r(ci, fx, ty + 3.0 + float(i % 4), 2, 3, [c("ff3cb8"), c("7ae8ff"), c("f0b820"), c("fff"), c("3acb9a")][(i + tier) % 5])
	for tx in [14, 392]:
		r(ci, tx, 10, 4, 86, c("2a2a38"))
		r(ci, tx - 8, 4, 20, 10, c("1a1a24"))
		for k in 4:
			r(ci, tx - 6 + k * 5, 6, 3, 6, c("fff6d0"))
	r(ci, 128, 12, 171, 70, c("0a0a10")); r(ci, 132, 16, 163, 62, c("201040"))
	truss(ci, 40, 387, 2)
	for px in [70, 130, 190, 250, 310, 370]:
		par_can(ci, px, 12, accent)
	speaker(ci, 56, 54, 34, 44); speaker(ci, 337, 54, 34, 44)
	speaker(ci, 96, 62, 28, 36); speaker(ci, 303, 62, 28, 36)
	r(ci, 0, STAGE_BACK, W, STAGE_LIP - STAGE_BACK, c("22222e"))
	for x in range(0, W, 12):
		r(ci, x, STAGE_BACK, 1, STAGE_LIP - STAGE_BACK, c("2c2c3a"))
	r(ci, 150, STAGE_BACK + 6, 127, 2, accent)
	lip(ci, c("12121a"), accent)
	r(ci, 0, STAGE_LIP + 8, W, H - STAGE_LIP - 8, c("1c5a2a"))
	for i in range(0, 12):
		r(ci, 0, STAGE_LIP + 8 + i * 8, W, 4, c("22682f"))
