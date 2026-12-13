extends Node3D

var jogador: CharacterBody3D
var bola: RigidBody3D
var camera: Camera3D
var velocidade := 7.0
var direcao := Vector2.ZERO
var chute_pedido := false
var placar_casa := 0
var placar_fora := 0
var tempo := 0.0
var label_info: Label
var label_dica: Label

func _ready():
    _criar_campo()
    _criar_jogador()
    _criar_bola()
    _criar_outros_jogadores()
    _criar_camera()
    _criar_interface()

func _criar_campo():
    var chao = MeshInstance3D.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(30, 48)
    chao.mesh = plane
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color("#267b3c")
    chao.material_override = mat
    add_child(chao)
    var col = StaticBody3D.new()
    var shape = CollisionShape3D.new()
    var box = BoxShape3D.new()
    box.size = Vector3(30, 0.2, 48)
    shape.shape = box
    shape.position.y = -0.12
    col.add_child(shape)
    add_child(col)
    _linha(Vector3(0,0.015,0), Vector3(30,0.02,0.08))
    _linha(Vector3(0,0.015,-24), Vector3(30,0.02,0.08))
    _linha(Vector3(0,0.015,24), Vector3(30,0.02,0.08))
    _linha(Vector3(-15,0.015,0), Vector3(0.08,0.02,48))
    _linha(Vector3(15,0.015,0), Vector3(0.08,0.02,48))
    _linha(Vector3(0,0.015,0), Vector3(30,0.02,0.08))
    var circle = MeshInstance3D.new()
    var torus = TorusMesh.new()
    torus.inner_radius = 4.8
    torus.outer_radius = 4.92
    circle.mesh = torus
    circle.position.y = 0.025
    circle.material_override = _material(Color.WHITE)
    add_child(circle)
    _criar_traves(-23.5)
    _criar_traves(23.5)

func _linha(pos, size):
    var m = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = size
    m.mesh = mesh
    m.position = pos
    m.material_override = _material(Color.WHITE)
    add_child(m)

func _criar_traves(z):
    for x in [-3.6, 3.6]:
        var post = MeshInstance3D.new()
        var mesh = CylinderMesh.new()
        mesh.top_radius = 0.07
        mesh.bottom_radius = 0.07
        mesh.height = 2.4
        post.mesh = mesh
        post.position = Vector3(x, 1.2, z)
        post.material_override = _material(Color.WHITE)
        add_child(post)
    var bar = MeshInstance3D.new()
    var bm = BoxMesh.new()
    bm.size = Vector3(7.2, 0.12, 0.12)
    bar.mesh = bm
    bar.position = Vector3(0, 2.4, z)
    bar.material_override = _material(Color.WHITE)
    add_child(bar)

func _criar_jogador():
    jogador = CharacterBody3D.new()
    jogador.name = "Jogador"
    var shape = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    shape.shape = capsule
    shape.position.y = 0.9
    jogador.add_child(shape)
    var body = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    body.mesh = mesh
    body.position.y = 0.9
    body.material_override = _material(Color("#e8e8e8"))
    jogador.add_child(body)
    var shirt = MeshInstance3D.new()
    var sm = BoxMesh.new()
    sm.size = Vector3(0.78, 0.65, 0.43)
    shirt.mesh = sm
    shirt.position = Vector3(0, 1.15, 0)
    shirt.material_override = _material(Color("#245bd6"))
    jogador.add_child(shirt)
    jogador.position = Vector3(0, 0, 5)
    add_child(jogador)

func _criar_bola():
    bola = RigidBody3D.new()
    bola.mass = 0.45
    var mesh = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.22
    sphere.height = 0.44
    mesh.mesh = sphere
    mesh.material_override = _material(Color.WHITE)
    bola.add_child(mesh)
    var cs = CollisionShape3D.new()
    var ss = SphereShape3D.new()
    ss.radius = 0.22
    cs.shape = ss
    bola.add_child(cs)
    bola.position = Vector3(0, 0.25, 2.8)
    add_child(bola)

func _criar_outros_jogadores():
    for i in range(10):
        var x = -11.0 + float(i % 5) * 5.5
        var z = -8.0 - float(i / 5) * 5.0
        _boneco(Vector3(x, 0, z), Color("#e7e7e7"))
    for i in range(11):
        var x = -11.0 + float(i % 5) * 5.5
        var z = 7.0 + float(i / 5) * 5.0
        _boneco(Vector3(x, 0, z), Color("#d63838"))

func _boneco(pos, cor):
    var n = Node3D.new()
    n.position = pos
    var b = MeshInstance3D.new()
    var cap = CapsuleMesh.new()
    cap.radius = 0.38
    cap.height = 1.65
    b.mesh = cap
    b.position.y = 0.83
    b.material_override = _material(cor)
    n.add_child(b)
    add_child(n)

func _criar_camera():
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 68
    add_child(camera)
    camera.position = jogador.position + Vector3(0, 3.8, 7.5)
    camera.look_at(jogador.position + Vector3(0, 1.0, -2.5), Vector3.UP)

func _criar_interface():
    var layer = CanvasLayer.new()
    add_child(layer)
    var top = ColorRect.new()
    top.color = Color(0.02, 0.04, 0.07, 0.78)
    top.position = Vector2(0, 0)
    top.size = Vector2(1280, 66)
    layer.add_child(top)
    label_info = Label.new()
    label_info.position = Vector2(25, 14)
    label_info.add_theme_font_size_override("font_size", 24)
    label_info.text = "%s  |  %s   0 x 0   •   00:00" % [Dados.clube, "AMISTOSO"]
    top.add_child(label_info)
    var back = Button.new()
    back.text = "SAIR"
    back.position = Vector2(1160, 12)
    back.size = Vector2(95, 42)
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Main.tscn"))
    layer.add_child(back)
    var pad = HBoxContainer.new()
    pad.position = Vector2(28, 570)
    pad.add_theme_constant_override("separation", 8)
    layer.add_child(pad)
    _controle(pad, "◀", Vector2(-1,0))
    _controle(pad, "▲", Vector2(0,-1))
    _controle(pad, "▼", Vector2(0,1))
    _controle(pad, "▶", Vector2(1,0))
    var kick = Button.new()
    kick.text = "CHUTAR"
    kick.position = Vector2(1080, 565)
    kick.size = Vector2(150, 100)
    kick.add_theme_font_size_override("font_size", 22)
    kick.pressed.connect(func(): chute_pedido = true)
    layer.add_child(kick)
    label_dica = Label.new()
    label_dica.text = "Movimente-se com os botões ou WASD. A câmera acompanha por trás."
    label_dica.position = Vector2(350, 650)
    label_dica.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(label_dica)

func _controle(parent, texto, vec):
    var b = Button.new()
    b.text = texto
    b.custom_minimum_size = Vector2(58, 58)
    b.button_down.connect(func(): direcao = vec)
    b.button_up.connect(func(): if direcao == vec: direcao = Vector2.ZERO)
    parent.add_child(b)

func _process(delta):
    tempo += delta
    if is_instance_valid(jogador):
        var alvo = jogador.global_position + Vector3(0, 3.8, 7.5)
        camera.global_position = camera.global_position.lerp(alvo, min(1.0, delta * 5.0))
        camera.look_at(jogador.global_position + Vector3(0, 1.0, -2.5), Vector3.UP)
    if label_info:
        var mins = int(tempo) / 60
        var secs = int(tempo) % 60
        label_info.text = "%s  |  AMISTOSO   %d x %d   •   %02d:%02d" % [Dados.clube, placar_casa, placar_fora, mins, secs]

func _physics_process(delta):
    var input_vec = direcao
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): input_vec.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): input_vec.x += 1
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): input_vec.y -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): input_vec.y += 1
    input_vec = input_vec.normalized()
    var move = Vector3(input_vec.x, 0, input_vec.y)
    jogador.velocity.x = move.x * velocidade
    jogador.velocity.z = move.z * velocidade
    jogador.velocity.y -= 20.0 * delta
    jogador.move_and_slide()
    if move.length() > 0.1:
        jogador.rotation.y = lerp_angle(jogador.rotation.y, atan2(-move.x, -move.z), delta * 10.0)
    if chute_pedido:
        chute_pedido = false
        var distancia = jogador.global_position.distance_to(bola.global_position)
        if distancia < 2.2:
            var frente = -jogador.global_transform.basis.z
            bola.apply_central_impulse((frente * 10.0 + Vector3.UP * 2.2))
    if bola.global_position.y < -2:
        bola.global_position = jogador.global_position + Vector3(0, 0.3, -1.0)
        bola.linear_velocity = Vector3.ZERO

func _material(cor):
    var m = StandardMaterial3D.new()
    m.albedo_color = cor
    return m
