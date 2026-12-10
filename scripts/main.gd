extends Node2D

const W := 720.0
const H := 1280.0
const LANES := [170.0, 360.0, 550.0]
const PLAYER_Y := 1010.0
const SAVE_PATH := "user://sky_night_market.cfg"
const SKINS := ["Mây Bông", "Cá Chép", "Đom Đóm"]
const SKIN_COSTS := [0, 80, 160]

var screen := "home"
var lane := 1
var hazards: Array = []
var particles: Array = []
var spawn_clock := 0.0
var elapsed := 0.0
var score := 0
var ingredients := 0
var hearts := 3
var shield_time := 0.0
var invulnerable_time := 0.0
var best_score := 0
var coins := 0
var equipped_skin := 0
var owned_skins := [true, false, false]
var sound_on := true
var rng := RandomNumberGenerator.new()
var t := 0.0
var touch_origin := Vector2.ZERO
var mouse_origin := Vector2.ZERO

func _ready() -> void:
    rng.randomize()
    _load_progress()
    set_process(true)
    queue_redraw()

func _process(delta: float) -> void:
    t += delta
    if screen == "play":
        elapsed += delta
        score = int(elapsed * 10.0)
        spawn_clock -= delta
        if spawn_clock <= 0.0:
            _spawn_object()
            spawn_clock = maxf(0.38, 0.82 - elapsed * 0.008)
        _update_objects(delta)
        if shield_time > 0.0:
            shield_time = maxf(0.0, shield_time - delta)
        if invulnerable_time > 0.0:
            invulnerable_time = maxf(0.0, invulnerable_time - delta)
    _update_particles(delta)
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            touch_origin = event.position
        else:
            _handle_gesture(touch_origin, event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            mouse_origin = event.position
        else:
            _handle_gesture(mouse_origin, event.position)

func _handle_gesture(start: Vector2, finish: Vector2) -> void:
    var delta := finish - start
    if screen == "play":
        if absf(delta.x) > 42.0 and absf(delta.x) > absf(delta.y):
            _move_lane(-1 if delta.x < 0.0 else 1)
        elif delta.length() < 28.0:
            var p := _to_design(finish)
            if p.x > 610.0 and p.y < 130.0:
                _finish_run()
            else:
                _activate_shield()
        return
    _handle_ui_tap(_to_design(finish))

func _to_design(point: Vector2) -> Vector2:
    var rect := get_viewport_rect().size
    return Vector2(point.x * W / rect.x, point.y * H / rect.y)

func _handle_ui_tap(p: Vector2) -> void:
    if screen == "home":
        if Rect2(190, 790, 340, 110).has_point(p):
            _start_run()
        elif Rect2(215, 930, 290, 90).has_point(p):
            screen = "wardrobe"
        elif Rect2(610, 42, 75, 75).has_point(p):
            sound_on = not sound_on
    elif screen == "wardrobe":
        if Rect2(35, 40, 100, 90).has_point(p):
            screen = "home"
        elif Rect2(75, 370, 570, 190).has_point(p):
            _select_skin(1)
        elif Rect2(75, 590, 570, 190).has_point(p):
            _select_skin(2)
    elif screen == "result":
        if Rect2(80, 830, 260, 100).has_point(p):
            _start_run()
        elif Rect2(380, 830, 260, 100).has_point(p):
            screen = "home"
    queue_redraw()

func _start_run() -> void:
    screen = "play"
    lane = 1
    hazards.clear()
    particles.clear()
    elapsed = 0.0
    score = 0
    ingredients = 0
    hearts = 3
    shield_time = 0.0
    invulnerable_time = 0.0
    spawn_clock = 0.4

func _move_lane(direction: int) -> void:
    lane = clampi(lane + direction, 0, 2)
    _burst(Vector2(LANES[lane], PLAYER_Y), Color(0.42, 0.88, 1.0), 8)

func _activate_shield() -> void:
    if ingredients > 0 and shield_time <= 0.0:
        ingredients -= 1
        shield_time = 1.8
        _burst(Vector2(LANES[lane], PLAYER_Y), Color(0.42, 0.9, 1.0), 24)

func _spawn_object() -> void:
    var item_lane := rng.randi_range(0, 2)
    var kind := "ingredient" if rng.randf() < 0.29 else "lantern"
    hazards.append({"lane": item_lane, "y": -80.0, "kind": kind, "speed": 390.0 + minf(elapsed * 5.0, 240.0)})

func _update_objects(delta: float) -> void:
    for i in range(hazards.size() - 1, -1, -1):
        var item: Dictionary = hazards[i]
        item["y"] = float(item["y"]) + float(item["speed"]) * delta
        hazards[i] = item
        if absf(float(item["y"]) - PLAYER_Y) < 52.0 and int(item["lane"]) == lane:
            if item["kind"] == "ingredient":
                ingredients = mini(ingredients + 1, 5)
                _burst(Vector2(LANES[lane], PLAYER_Y), Color(1.0, 0.76, 0.28), 16)
            elif shield_time > 0.0:
                _burst(Vector2(LANES[lane], PLAYER_Y), Color(0.45, 0.9, 1.0), 20)
            elif invulnerable_time <= 0.0:
                hearts -= 1
                invulnerable_time = 1.1
                _burst(Vector2(LANES[lane], PLAYER_Y), Color(1.0, 0.35, 0.42), 22)
                if hearts <= 0:
                    hazards.remove_at(i)
                    _finish_run()
                    return
            hazards.remove_at(i)
        elif float(item["y"]) > H + 100.0:
            hazards.remove_at(i)

func _finish_run() -> void:
    if screen != "play":
        return
    screen = "result"
    best_score = maxi(best_score, score)
    coins += ingredients * 5 + int(score / 50.0)
    _save_progress()

func _select_skin(index: int) -> void:
    if owned_skins[index]:
        equipped_skin = index
    elif coins >= SKIN_COSTS[index]:
        coins -= SKIN_COSTS[index]
        owned_skins[index] = true
        equipped_skin = index
        _save_progress()

func _update_particles(delta: float) -> void:
    for i in range(particles.size() - 1, -1, -1):
        var p: Dictionary = particles[i]
        p["life"] = float(p["life"]) - delta
        p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
        particles[i] = p
        if float(p["life"]) <= 0.0:
            particles.remove_at(i)

func _burst(pos: Vector2, color: Color, amount: int) -> void:
    for i in amount:
        var angle := rng.randf_range(0.0, TAU)
        var speed := rng.randf_range(45.0, 210.0)
        particles.append({"pos": pos, "vel": Vector2(cos(angle), sin(angle)) * speed, "life": rng.randf_range(0.28, 0.72), "max": 0.72, "color": color, "size": rng.randf_range(3.0, 8.0)})

func _draw() -> void:
    _draw_sky()
    match screen:
        "home": _draw_home()
        "play": _draw_game()
        "result": _draw_result()
        "wardrobe": _draw_wardrobe()
    _draw_particles()

func _draw_sky() -> void:
    draw_rect(Rect2(0, 0, W, H), Color("09142f"))
    draw_rect(Rect2(0, 0, W, 450), Color("172b55"))
    for i in 28:
        var x := fposmod(float(i * 137 + 31), W)
        var y := fposmod(float(i * 211 + 45) + t * (8.0 + float(i % 4) * 2.0), 850.0)
        var twinkle := 0.45 + 0.45 * sin(t * 2.0 + float(i))
        draw_circle(Vector2(x, y), 1.2 + float(i % 3) * 0.5, Color(0.72, 0.84, 1.0, twinkle))
    draw_circle(Vector2(590, 180), 50, Color(1.0, 0.84, 0.55, 0.9))
    draw_circle(Vector2(607, 165), 48, Color("172b55"))

func _draw_home() -> void:
    _text("CHỢ ĐÊM", Vector2(70, 105), 28, Color(0.68, 0.88, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
    _text("TRÊN MÂY", Vector2(70, 188), 62, Color(1.0, 0.82, 0.46), HORIZONTAL_ALIGNMENT_LEFT)
    _text("Một chuyến phiêu lưu lấp lánh giữa tầng mây", Vector2(70, 232), 20, Color(0.78, 0.84, 0.96), HORIZONTAL_ALIGNMENT_LEFT)
    _draw_market_island(Vector2(360, 540), 1.0)
    _draw_player(Vector2(360 + sin(t * 1.7) * 8.0, 600), 0.9)
    _panel(Rect2(72, 690, 576, 70), Color(0.09, 0.17, 0.32, 0.9))
    _text("KỶ LỤC  %05d" % best_score, Vector2(105, 735), 22, Color(0.9, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
    _text("◆  %d" % coins, Vector2(575, 735), 22, Color(1.0, 0.79, 0.35), HORIZONTAL_ALIGNMENT_RIGHT)
    _button(Rect2(190, 790, 340, 100), "BẮT ĐẦU", Color(0.98, 0.62, 0.25))
    _button(Rect2(215, 920, 290, 78), "TỦ TRANG PHỤC", Color(0.23, 0.42, 0.68))
    _text("Vuốt để né  •  Chạm để dùng nguyên liệu tạo khiên", Vector2(360, 1055), 17, Color(0.68, 0.76, 0.9), HORIZONTAL_ALIGNMENT_CENTER)
    _text("Chơi miễn phí • Trang phục chỉ thay đổi ngoại hình", Vector2(360, 1195), 15, Color(0.52, 0.62, 0.78), HORIZONTAL_ALIGNMENT_CENTER)
    _sound_badge()

func _draw_market_island(center: Vector2, scale: float) -> void:
    draw_ellipse(center + Vector2(0, 100) * scale, Vector2(220, 65) * scale, Color(0.12, 0.27, 0.38))
    draw_ellipse(center + Vector2(0, 70) * scale, Vector2(240, 52) * scale, Color(0.22, 0.42, 0.47))
    for i in 5:
        var x := center.x - 150.0 * scale + float(i) * 75.0 * scale
        draw_line(Vector2(x, center.y + 40 * scale), Vector2(x, center.y + 120 * scale), Color(0.65, 0.47, 0.3), 5.0 * scale)
        var tent_color := [Color("ef795e"), Color("efbd59"), Color("6fc4a2"), Color("a17dd1"), Color("f08c69")][i]
        draw_colored_polygon(PackedVector2Array([Vector2(x - 37 * scale, center.y + 45 * scale), Vector2(x, center.y - 5 * scale), Vector2(x + 37 * scale, center.y + 45 * scale)]), tent_color)
        draw_line(Vector2(x, center.y - 4 * scale), Vector2(x, center.y + 28 * scale), Color(1.0, 0.89, 0.58), 2.0 * scale)
    for i in 4:
        var lx := center.x - 115.0 * scale + i * 76.0 * scale
        draw_circle(Vector2(lx, center.y - 62.0 * scale + sin(t * 1.8 + i) * 5.0), 11.0 * scale, Color(1.0, 0.74, 0.31, 0.18))
        draw_circle(Vector2(lx, center.y - 62.0 * scale + sin(t * 1.8 + i) * 5.0), 5.0 * scale, Color(1.0, 0.84, 0.48))

func _draw_game() -> void:
    for x in [265.0, 455.0]:
        draw_line(Vector2(x, 170), Vector2(x, 1145), Color(0.45, 0.62, 0.86, 0.17), 2.0)
    _panel(Rect2(34, 36, 652, 112), Color(0.045, 0.09, 0.19, 0.88))
    _text("ĐIỂM  %05d" % score, Vector2(62, 84), 25, Color(0.96, 0.96, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
    _text("◆ %d" % ingredients, Vector2(62, 123), 20, Color(1.0, 0.78, 0.36), HORIZONTAL_ALIGNMENT_LEFT)
    for i in 3:
        _draw_heart(Vector2(430 + i * 38, 88), i < hearts, 0.85)
    _panel(Rect2(610, 52, 58, 58), Color(0.18, 0.29, 0.46))
    _text("Ⅱ", Vector2(639, 91), 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    for item in hazards:
        var pos := Vector2(LANES[int(item["lane"])], float(item["y"]))
        if item["kind"] == "ingredient":
            draw_circle(pos, 21 + sin(t * 7.0 + pos.y * 0.01) * 3.0, Color(1.0, 0.76, 0.22, 0.25))
            draw_circle(pos, 13, Color(1.0, 0.78, 0.28))
            _text("◆", pos + Vector2(0, 7), 16, Color("fff4c2"), HORIZONTAL_ALIGNMENT_CENTER)
        else:
            draw_circle(pos, 29, Color(1.0, 0.33, 0.28, 0.18))
            draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -26), pos + Vector2(23, 0), pos + Vector2(0, 26), pos + Vector2(-23, 0)]), Color(0.94, 0.39, 0.35))
            draw_circle(pos, 6, Color(1.0, 0.82, 0.51))
    _draw_player(Vector2(LANES[lane], PLAYER_Y), 1.0)
    if shield_time > 0.0:
        draw_arc(Vector2(LANES[lane], PLAYER_Y), 56 + sin(t * 12) * 4, 0, TAU, 48, Color(0.48, 0.91, 1.0, 0.85), 5)
    _text("VUỐT TRÁI / PHẢI  •  CHẠM: KHIÊN (%d)" % ingredients, Vector2(360, 1197), 17, Color(0.75, 0.82, 0.95), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_result() -> void:
    _draw_market_island(Vector2(360, 380), 0.8)
    _panel(Rect2(45, 520, 630, 510), Color(0.055, 0.10, 0.20, 0.95))
    _text("CHUYẾN ĐI KẾT THÚC", Vector2(360, 605), 34, Color(1.0, 0.82, 0.46), HORIZONTAL_ALIGNMENT_CENTER)
    _text("%05d" % score, Vector2(360, 715), 72, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    _text("ĐIỂM", Vector2(360, 754), 19, Color(0.7, 0.8, 0.95), HORIZONTAL_ALIGNMENT_CENTER)
    _text("Nhặt được %d nguyên liệu" % ingredients, Vector2(360, 820), 23, Color(0.98, 0.82, 0.52), HORIZONTAL_ALIGNMENT_CENTER)
    _text("+%d xu   •   Kỷ lục %d" % [ingredients * 5 + int(score / 50.0), best_score], Vector2(360, 870), 19, Color(0.77, 0.87, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
    _button(Rect2(80, 930, 260, 86), "CHƠI LẠI", Color(0.98, 0.62, 0.25))
    _button(Rect2(380, 930, 260, 86), "VỀ ĐẢO", Color(0.23, 0.42, 0.68))

func _draw_wardrobe() -> void:
    _text("←", Vector2(74, 100), 42, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    _text("TỦ TRANG PHỤC", Vector2(360, 108), 34, Color(1.0, 0.82, 0.46), HORIZONTAL_ALIGNMENT_CENTER)
    _text("◆  %d xu" % coins, Vector2(360, 160), 20, Color(0.98, 0.85, 0.57), HORIZONTAL_ALIGNMENT_CENTER)
    _draw_skin_card(Rect2(75, 250, 570, 190), 1, "Mây Bông", "Người bạn đồng hành mềm như mây", 0)
    _draw_skin_card(Rect2(75, 480, 570, 190), 2, "Cá Chép", "Vảy ngọc lấp lánh dưới trăng", 1)
    _draw_skin_card(Rect2(75, 710, 570, 190), 3, "Đom Đóm", "Để lại vệt sáng trên đường bay", 2)
    _text("Trang phục chỉ mang tính thẩm mỹ", Vector2(360, 1010), 18, Color(0.67, 0.77, 0.91), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_skin_card(rect: Rect2, icon: int, title: String, subtitle: String, index: int) -> void:
    _panel(rect, Color(0.10, 0.17, 0.31, 0.95))
    _draw_player(Vector2(rect.position.x + 95, rect.position.y + 100), 0.55, index)
    _text(title, Vector2(rect.position.x + 165, rect.position.y + 72), 25, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
    _text(subtitle, Vector2(rect.position.x + 165, rect.position.y + 108), 16, Color(0.72, 0.81, 0.93), HORIZONTAL_ALIGNMENT_LEFT)
    var label := "ĐANG DÙNG" if equipped_skin == index else ("ĐÃ SỞ HỮU" if owned_skins[index] else "%d xu" % SKIN_COSTS[index])
    _text(label, Vector2(rect.position.x + 165, rect.position.y + 153), 17, Color(1.0, 0.79, 0.39), HORIZONTAL_ALIGNMENT_LEFT)

func _draw_player(pos: Vector2, scale: float, skin: int = -1) -> void:
    var active_skin := equipped_skin if skin < 0 else skin
    var bob := sin(t * 5.0) * 4.0 * scale
    var color := [Color("d5f2ff"), Color("ffb866"), Color("a4f3bc")][active_skin]
    draw_ellipse(pos + Vector2(0, 26 * scale), Vector2(34, 10) * scale, Color(0.02, 0.04, 0.11, 0.35))
    draw_circle(pos + Vector2(0, bob), 31 * scale, Color(0.34, 0.72, 0.91, 0.2))
    draw_circle(pos + Vector2(0, bob), 24 * scale, color)
    draw_circle(pos + Vector2(-7, bob - 2 * scale), 3.3 * scale, Color(0.12, 0.2, 0.34))
    draw_circle(pos + Vector2(7, bob - 2 * scale), 3.3 * scale, Color(0.12, 0.2, 0.34))
    draw_arc(pos + Vector2(0, bob + 1 * scale), 8 * scale, 0.25, PI - 0.25, 16, Color(0.45, 0.3, 0.36), 2 * scale)
    draw_circle(pos + Vector2(-26 * scale, bob + 3 * scale), 7 * scale, Color(1.0, 0.61, 0.58, 0.7))
    draw_circle(pos + Vector2(26 * scale, bob + 3 * scale), 7 * scale, Color(1.0, 0.61, 0.58, 0.7))
    if active_skin == 2:
        for i in 4:
            draw_circle(pos + Vector2(cos(t * 2 + i * PI / 2), sin(t * 2 + i * PI / 2)) * 38 * scale, 3 * scale, Color(1.0, 0.87, 0.4, 0.8))

func _draw_heart(pos: Vector2, filled: bool, scale: float) -> void:
    var c := Color(1.0, 0.35, 0.43) if filled else Color(0.35, 0.43, 0.58, 0.65)
    draw_circle(pos + Vector2(-6, -2) * scale, 8 * scale, c)
    draw_circle(pos + Vector2(6, -2) * scale, 8 * scale, c)
    draw_colored_polygon(PackedVector2Array([pos + Vector2(-14, 0) * scale, pos + Vector2(14, 0) * scale, pos + Vector2(0, 14) * scale]), c)

func _draw_particles() -> void:
    for p in particles:
        var alpha := clampf(float(p["life"]) / float(p["max"]), 0.0, 1.0)
        var c: Color = p["color"]
        c.a = alpha
        draw_circle(p["pos"], float(p["size"]) * alpha, c)

func _panel(rect: Rect2, color: Color) -> void:
    draw_rect(rect.grow(5), Color(0.15, 0.27, 0.48, color.a * 0.36))
    draw_rect(rect, color)
    draw_rect(Rect2(rect.position, Vector2(rect.size.x, 3)), Color(0.72, 0.85, 1.0, 0.18))

func _button(rect: Rect2, label: String, color: Color) -> void:
    var pulse := 1.0 + sin(t * 3.0) * 0.018
    var r := Rect2(rect.position - (rect.size * (pulse - 1.0) * 0.5), rect.size * pulse)
    draw_rect(r.grow(8), Color(color.r, color.g, color.b, 0.17))
    draw_rect(r, color)
    draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8, 3)), Color(1, 1, 1, 0.27))
    _text(label, Vector2(r.position.x + r.size.x / 2.0, r.position.y + r.size.y / 2.0 + 10), 25, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)

func _sound_badge() -> void:
    draw_rect(Rect2(615, 47, 70, 70), Color(0.13, 0.22, 0.38, 0.9))
    _text("♪" if sound_on else "×", Vector2(650, 94), 32, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)

func _text(value: String, pos: Vector2, size: int, color: Color, align: HorizontalAlignment) -> void:
    var font := ThemeDB.fallback_font
    if font:
        draw_string(font, pos, value, align, W - 80, size, color)

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in 32:
        var a := TAU * float(i) / 32.0
        points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
    draw_colored_polygon(points, color)

func _load_progress() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) == OK:
        best_score = int(cfg.get_value("progress", "best", 0))
        coins = int(cfg.get_value("progress", "coins", 0))
        equipped_skin = int(cfg.get_value("progress", "skin", 0))
        owned_skins = cfg.get_value("progress", "owned", [true, false, false])

func _save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("progress", "best", best_score)
    cfg.set_value("progress", "coins", coins)
    cfg.set_value("progress", "skin", equipped_skin)
    cfg.set_value("progress", "owned", owned_skins)
    cfg.save(SAVE_PATH)
