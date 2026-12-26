extends Node3D

const PLAYER_SPEED := 7.0
const CAR_SPEED := 17.0
var player: CharacterBody3D
var camera: Camera3D
var current_car: Node3D
var in_car := false
var wanted := 0
var cash := 2500
var mission_done := false
var enemies: Array[Node3D] = []
var hud: Label
var message: Label
var shoot_cooldown := 0.0

func _ready() -> void:
    _setup_input()
    randomize()
    _build_world()
    _build_player()
    _build_ui()
    _make_car(Vector3(5, 0.55, 2), "ВАЗ-2106", Color(0.55, 0.12, 0.08), 17.0)
    _make_car(Vector3(-8, 0.55, -5), "УАЗ-469", Color(0.32, 0.36, 0.22), 13.0)
    _make_car(Vector3(12, 0.8, -15), "ГАЗ-53", Color(0.72, 0.68, 0.48), 10.0)
    _make_car(Vector3(-16, 0.55, 12), "Москвич-2141", Color(0.18, 0.27, 0.48), 15.0)
    _spawn_npc(Vector3(10, 0, 9), "Местный")
    _spawn_npc(Vector3(-10, 0, -12), "Должник")
    _spawn_npc(Vector3(18, 0, 5), "Сторож")
    _show_message("Юбилейный, 1998 год. Денис вернулся домой. Подойди к машине и нажми E.")

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.62, 0.65, 0.58)
    e.ambient_light_energy = 0.8
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -35, 0)
    sun.light_energy = 1.15
    add_child(sun)
    _box(Vector3(0, -0.25, 0), Vector3(100, 0.5, 100), Color(0.25, 0.31, 0.24), self)
    _box(Vector3(0, 0.02, 0), Vector3(100, 0.08, 9), Color(0.16, 0.17, 0.16), self)
    _box(Vector3(0, 0.03, 0), Vector3(9, 0.08, 100), Color(0.16, 0.17, 0.16), self)
    for i in range(-4, 5):
        _box(Vector3(i * 12.0, 0.07, 0), Vector3(0.22, 0.025, 9), Color(0.78, 0.7, 0.48), self)
    for p in [Vector3(-23,0,-18), Vector3(23,0,-20), Vector3(-24,0,22), Vector3(25,0,23), Vector3(0,0,-31), Vector3(0,0,32)]:
        _building(p)
    for x in [-12.0, -8.0, -4.0, 4.0, 8.0, 12.0]:
        _box(Vector3(x, 0.65, 13), Vector3(3.2, 1.3, 2.8), Color(0.36, 0.34, 0.29), self)
        _box(Vector3(x, 1.4, 13), Vector3(3.4, 0.18, 3.0), Color(0.22, 0.2, 0.18), self)
    _box(Vector3(-5, 0.6, -13), Vector3(5, 1.2, 3), Color(0.65, 0.55, 0.34), self)
    _box(Vector3(-5, 1.35, -13), Vector3(5.2, 0.25, 3.2), Color(0.28, 0.16, 0.1), self)
    _label3d("ПРОДУКТЫ", Vector3(-5, 2.3, -13), Color(1,0.86,0.52))
    for i in range(24):
        var x := randf_range(-42, 42)
        var z := randf_range(-42, 42)
        if abs(x) < 7 or abs(z) < 7: continue
        _tree(Vector3(x, 0, z))

func _building(pos: Vector3) -> void:
    var h := randf_range(7.0, 12.0)
    var c: Color = [Color(0.62,0.58,0.48), Color(0.48,0.55,0.55), Color(0.67,0.56,0.43), Color(0.53,0.49,0.43)].pick_random()
    _box(pos + Vector3(0,h/2,0), Vector3(12,h,9), c, self)
    _box(pos + Vector3(0,h+0.15,0), Vector3(12.4,0.3,9.4), Color(0.25,0.24,0.22), self)
    for floor_i in range(1, int(h/2)):
        for wx in [-4.0, 0.0, 4.0]:
            _box(pos + Vector3(wx, floor_i*2.0, 4.56), Vector3(1.25,0.9,0.08), Color(0.12,0.19,0.22), self)

func _tree(pos: Vector3) -> void:
    _box(pos + Vector3(0,0.8,0), Vector3(0.45,1.6,0.45), Color(0.28,0.19,0.12), self)
    var crown := MeshInstance3D.new()
    var m := SphereMesh.new()
    m.radius = 1.5
    m.height = 3.0
    crown.mesh = m
    crown.position = pos + Vector3(0,2.4,0)
    crown.material_override = _mat([Color(0.13,0.25,0.14), Color(0.2,0.3,0.16), Color(0.25,0.31,0.18)].pick_random())
    add_child(crown)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Denis"
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.7
    body.mesh = mesh
    body.position.y = 0.85
    body.material_override = _mat(Color(0.18,0.2,0.22))
    player.add_child(body)
    var head := MeshInstance3D.new()
    var hm := SphereMesh.new()
    hm.radius = 0.28
    hm.height = 0.56
    head.mesh = hm
    head.position = Vector3(0,1.72,0)
    head.material_override = _mat(Color(0.72,0.53,0.38))
    player.add_child(head)
    var col := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.7
    col.shape = shape
    col.position.y = 0.85
    player.add_child(col)
    add_child(player)
    player.position = Vector3(0,0,4)
    camera = Camera3D.new()
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 34
    camera.position = Vector3(20,25,20)
    camera.rotation_degrees = Vector3(-42,45,0)
    add_child(camera)
    camera.current = true

func _make_car(pos: Vector3, car_name: String, color: Color, speed: float) -> void:
    var car := Node3D.new()
    car.position = pos
    car.set_meta("car_name", car_name)
    car.set_meta("speed", speed)
    car.set_meta("velocity", Vector3.ZERO)
    var chassis := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2.1,0.75,4.0)
    chassis.mesh = box
    chassis.position.y = 0.65
    chassis.material_override = _mat(color)
    car.add_child(chassis)
    var cabin := MeshInstance3D.new()
    var cb := BoxMesh.new()
    cb.size = Vector3(1.7,0.7,1.9)
    cabin.mesh = cb
    cabin.position = Vector3(0,1.25,-0.15)
    cabin.material_override = _mat(Color(0.15,0.2,0.22))
    car.add_child(cabin)
    for x in [-0.95,0.95]:
        for z in [-1.25,1.25]:
            var wheel := MeshInstance3D.new()
            var wm := CylinderMesh.new()
            wm.top_radius = 0.38
            wm.bottom_radius = 0.38
            wm.height = 0.22
            wheel.mesh = wm
            wheel.rotation.z = PI/2
            wheel.position = Vector3(x,0.4,z)
            wheel.material_override = _mat(Color(0.06,0.06,0.06))
            car.add_child(wheel)
    add_child(car)
    car.add_to_group("cars")

func _spawn_npc(pos: Vector3, npc_name: String) -> void:
    var npc := Node3D.new()
    npc.position = pos
    var mesh := MeshInstance3D.new()
    var cap := CapsuleMesh.new()
    cap.radius = 0.38
    cap.height = 1.6
    mesh.mesh = cap
    mesh.position.y = 0.8
    mesh.material_override = _mat(Color(0.45,0.24,0.16))
    npc.add_child(mesh)
    npc.set_meta("npc_name", npc_name)
    npc.set_meta("hp", 3)
    add_child(npc)
    enemies.append(npc)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = Label.new()
    hud.position = Vector2(18,16)
    hud.add_theme_color_override("font_color", Color(1,0.9,0.68))
    hud.add_theme_font_size_override("font_size", 18)
    layer.add_child(hud)
    message = Label.new()
    message.position = Vector2(18,620)
    message.add_theme_color_override("font_color", Color(1,0.9,0.68))
    message.add_theme_font_size_override("font_size", 17)
    layer.add_child(message)

func _process(delta: float) -> void:
    shoot_cooldown = maxf(0.0, shoot_cooldown-delta)
    if in_car and is_instance_valid(current_car):
        var v: Vector3 = current_car.get_meta("velocity")
        var input := Input.get_axis("move_back", "move_forward")
        var turn := Input.get_axis("move_left", "move_right")
        v = v.lerp(-current_car.global_basis.z * input * float(current_car.get_meta("speed")), delta*2.2)
        current_car.rotate_y(-turn*delta*1.7)
        current_car.set_meta("velocity", v)
        current_car.position += v*delta
        player.global_position = current_car.global_position + Vector3(0,0.2,0)
    else:
        var dir := Vector3.ZERO
        dir.x = Input.get_axis("move_left","move_right")
        dir.z = Input.get_axis("move_forward","move_back")
        dir = dir.normalized()
        player.velocity.x = dir.x*PLAYER_SPEED
        player.velocity.z = dir.z*PLAYER_SPEED
        player.move_and_slide()
        if dir.length() > 0.1:
            player.rotation.y = atan2(-dir.x,-dir.z)
    camera.global_position = camera.global_position.lerp(player.global_position + Vector3(20,25,20), delta*4)
    camera.look_at(player.global_position)
    hud.text = "ЮБИЛЕЙНЫЙ • 1998\nДЕНИС  |  Наличные: $%d\nРозыск: %s\n%s" % [cash, "★".repeat(wanted), "За рулём: "+str(current_car.get_meta("car_name")) if in_car else "Пешком"]
    if Input.is_action_just_pressed("interact"):
        _toggle_car()
    if Input.is_action_just_pressed("mission"):
        _start_mission()
    if Input.is_action_just_pressed("fire"):
        _fire()
    if Input.is_action_just_pressed("escape_car") and in_car:
        _toggle_car()

func _toggle_car() -> void:
    if in_car:
        player.global_position = current_car.global_position + current_car.global_basis.x*2.5
        current_car.set_meta("velocity",Vector3.ZERO)
        in_car = false
        current_car = null
        _show_message("Денис вышел из машины.")
        return
    var nearest: Node3D
    var dist := 3.5
    for car in get_tree().get_nodes_in_group("cars"):
        var d := player.global_position.distance_to(car.global_position)
        if d < dist:
            dist = d
            nearest = car
    if nearest:
        current_car = nearest
        in_car = true
        _show_message("Угон: "+str(nearest.get_meta("car_name"))+". Поехали!")
    else:
        _show_message("Рядом нет машины. Подойди ближе.")

func _start_mission() -> void:
    if mission_done:
        _show_message("Дело закрыто. На сегодня хватит.")
    else:
        _show_message("ЗАДАНИЕ: найди должника у гаражей и поговори с ним. Нажми ЛКМ рядом с ним.")
        cash += 0

func _fire() -> void:
    if shoot_cooldown > 0: return
    shoot_cooldown = 0.35
    var nearest: Node3D
    var dist := 4.5
    for npc in enemies:
        if not is_instance_valid(npc): continue
        var d := player.global_position.distance_to(npc.global_position)
        if d < dist:
            nearest = npc
            dist = d
    if nearest:
        var hp := int(nearest.get_meta("hp"))-1
        nearest.set_meta("hp",hp)
        if hp <= 0:
            enemies.erase(nearest)
            nearest.queue_free()
            cash += 250
            wanted = mini(5,wanted+1)
            mission_done = true
            _show_message("Цель устранена. +$250. Розыск повышен.")
        else:
            _show_message("Попадание! Осталось здоровья: "+str(hp))
    else:
        _show_message("Выстрел в воздух. Цель слишком далеко.")

func _box(pos: Vector3, size: Vector3, color: Color, parent: Node) -> void:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(color)
    parent.add_child(node)

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.92
    return m

func _label3d(text_value: String, pos: Vector3, color: Color) -> void:
    var l := Label3D.new()
    l.text = text_value
    l.position = pos
    l.modulate = color
    l.font_size = 48
    add_child(l)

func _show_message(text_value: String) -> void:
    if is_instance_valid(message):
        message.text = text_value

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_E:
            _toggle_car()
        elif event.keycode == KEY_F:
            _start_mission()
        elif event.keycode == KEY_SPACE:
            _fire()

func _setup_input() -> void:
    var binds := {
        "move_forward": [KEY_W, KEY_UP],
        "move_back": [KEY_S, KEY_DOWN],
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT],
        "interact": [KEY_E],
        "mission": [KEY_F],
        "fire": [KEY_SPACE],
        "escape_car": [KEY_ESCAPE]
    }
    for action in binds:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for key in binds[action]:
            var ev := InputEventKey.new()
            ev.physical_keycode = key
            InputMap.action_add_event(action, ev)
