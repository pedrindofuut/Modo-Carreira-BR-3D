extends Control

var divisao: OptionButton
var clube: OptionButton
var nome: LineEdit
var idade: SpinBox
var posicao: OptionButton
var pagina := "menu"

func _ready():
    _menu()

func _limpar():
    for c in get_children():
        c.queue_free()

func _fundo():
    var bg = ColorRect.new()
    bg.color = Color("#101b2a")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

func _coluna():
    var center = CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)
    var panel = PanelContainer.new()
    panel.custom_minimum_size = Vector2(540, 0)
    center.add_child(panel)
    var box = VBoxContainer.new()
    box.add_theme_constant_override("separation", 14)
    panel.add_child(box)
    return box

func _titulo(box, texto, tamanho=30):
    var l = Label.new()
    l.text = texto
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.add_theme_font_size_override("font_size", tamanho)
    l.add_theme_color_override("font_color", Color.WHITE)
    box.add_child(l)

func _botao(box, texto, callback):
    var b = Button.new()
    b.text = texto
    b.custom_minimum_size.y = 54
    b.pressed.connect(callback)
    box.add_child(b)

func _menu():
    pagina = "menu"
    _limpar()
    _fundo()
    var box = _coluna()
    _titulo(box, "MODO CARREIRA BR", 38)
    _titulo(box, "TEMPORADA 2027  •  FUTEBOL 3D", 16)
    var sub = Label.new()
    sub.text = "Construa sua carreira. Conquiste seu espaço."
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    box.add_child(sub)
    _botao(box, "NOVA CARREIRA", _criar_jogador)
    _botao(box, "CONTINUAR", _criar_jogador)
    _botao(box, "CONFIGURAÇÕES", func(): _aviso("Configurações serão adicionadas nas próximas versões."))
    _titulo(box, "PROTÓTIPO 3D • CÂMERA ATRÁS DO JOGADOR", 12)

func _criar_jogador():
    pagina = "criar"
    _limpar()
    _fundo()
    var box = _coluna()
    _titulo(box, "CRIE SEU JOGADOR")
    nome = LineEdit.new()
    nome.placeholder_text = "Nome do jogador"
    nome.text = "Pedro"
    box.add_child(nome)
    idade = SpinBox.new()
    idade.min_value = 16
    idade.max_value = 40
    idade.value = 18
    idade.prefix = "Idade: "
    box.add_child(idade)
    posicao = OptionButton.new()
    for p in ["ATA", "PE", "PD", "MEI", "MC", "VOL", "LE", "LD", "ZAG", "GOL"]:
        posicao.add_item(p)
    posicao.select(3)
    box.add_child(posicao)
    _botao(box, "AVANÇAR PARA ESCOLHA DO CLUBE", _escolher_clube)
    _botao(box, "VOLTAR", _menu)

func _escolher_clube():
    pagina = "clube"
    _limpar()
    _fundo()
    var box = _coluna()
    _titulo(box, "ESCOLHA SEU CLUBE")
    var resumo = Label.new()
    resumo.text = "Temporada 2027 • 160 clubes nas Séries A, B, C e D"
    resumo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    box.add_child(resumo)
    divisao = OptionButton.new()
    for d in Dados.CLUBES.keys():
        divisao.add_item(d)
    box.add_child(divisao)
    clube = OptionButton.new()
    box.add_child(clube)
    divisao.item_selected.connect(func(i): _popular_clubes(divisao.get_item_text(i)))
    _popular_clubes("Série A")
    _botao(box, "COMEÇAR CARREIRA", _iniciar)
    _botao(box, "VOLTAR", _criar_jogador)

func _popular_clubes(d):
    clube.clear()
    for c in Dados.CLUBES[d]:
        clube.add_item(c)

func _iniciar():
    Dados.nome_jogador = nome.text.strip_edges() if not nome.text.strip_edges().is_empty() else "Jogador"
    Dados.idade = int(idade.value)
    Dados.posicao = posicao.get_item_text(posicao.selected)
    Dados.divisao = divisao.get_item_text(divisao.selected)
    Dados.clube = clube.get_item_text(clube.selected)
    Dados.overall = 68 if Dados.divisao == "Série A" else (64 if Dados.divisao == "Série B" else (60 if Dados.divisao == "Série C" else 56))
    _carreira()

func _carreira():
    pagina = "carreira"
    _limpar()
    _fundo()
    var box = _coluna()
    _titulo(box, "CENTRAL DA CARREIRA")
    var info = Label.new()
    info.text = "%s  •  %d anos\n%s | %s\nOVR %d" % [Dados.nome_jogador, Dados.idade, Dados.posicao, Dados.clube, Dados.overall]
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size", 22)
    box.add_child(info)
    _botao(box, "JOGAR PARTIDA", func(): get_tree().change_scene_to_file("res://scenes/Match3D.tscn"))
    _botao(box, "ELENCO", func(): _aviso("Elencos completos serão adicionados em uma próxima atualização."))
    _botao(box, "VOLTAR AO MENU", _menu)

func _aviso(msg):
    var d = AcceptDialog.new()
    d.dialog_text = msg
    add_child(d)
    d.popup_centered()
