extends Node2D

var screen_size : Vector2
var player_pos : Vector2
const PLAYER_RADIUS : float = 20.0
var player_speed : float = 400.0

var blocks : Array = []
var block_spawn_timer : float = 0.0
var block_spawn_interval : float = 1.5
var block_speed : float = 200.0

var score : float = 0.0
var game_over : bool = false
var time_elapsed : float = 0.0

var score_label : Label
var game_over_label : Label

func _ready() -> void:
	screen_size = get_viewport_rect().size
	player_pos = Vector2(screen_size.x * 0.5, screen_size.y - 80)
	
	score_label = Label.new()
	score_label.add_theme_font_size_override("font_size", 24)
	score_label.position = Vector2(10, 10)
	add_child(score_label)
	
	game_over_label = Label.new()
	game_over_label.add_theme_font_size_override("font_size", 32)
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.visible = false
	add_child(game_over_label)

func _process(delta: float) -> void:
	if game_over:
		return
	
	# controle por teclado
	var dir : int = 0
	if Input.is_key_pressed(KEY_LEFT):
		dir -= 1
	if Input.is_key_pressed(KEY_RIGHT):
		dir += 1
	if dir != 0:
		player_pos.x = clamp(player_pos.x + dir * player_speed * delta, PLAYER_RADIUS, screen_size.x - PLAYER_RADIUS)
	
	# atualização de tempo e pontuação
	score += delta
	time_elapsed += delta
	score_label.text = "Pontuação: %d" % int(score)
	
	# aumento de dificuldade a cada 10 segundos
	if int(time_elapsed) % 10 == 0 and time_elapsed > 0:
		block_spawn_interval = max(0.3, block_spawn_interval * 0.95)
		block_speed *= 1.05
	
	# spawn de blocos
	block_spawn_timer += delta
	if block_spawn_timer >= block_spawn_interval:
		_spawn_block()
		block_spawn_timer = 0.0
	
	# movimento dos blocos
	for b in blocks:
		b["position"].y += b["speed"] * delta
	
	# remover blocos fora da tela
	blocks = blocks.filter(func(b): return b["position"].y < screen_size.y + b["size"].y)
	
	# checagem de colisão
	for b in blocks:
		if _circle_rect_collision(player_pos, PLAYER_RADIUS, b["position"], b["size"]):
			_game_over()
			break
	
	queue_redraw()

func _draw() -> void:
	# fundo futurista
	draw_rect(Rect2(Vector2.ZERO, screen_size), Color(0, 0, 0.1))
	# bolinha do jogador
	draw_circle(player_pos, PLAYER_RADIUS, Color(0, 0.8, 1))
	# blocos
	for b in blocks:
		draw_rect(Rect2(b["position"], b["size"]), Color(0, 1, 1))

func _input(event) -> void:
	if game_over:
		if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			_restart()
		return
	
	# toque/arraste
	if event is InputEventScreenDrag:
		_set_player_x(event.position.x)
	elif event is InputEventScreenTouch and event.pressed:
		_set_player_x(event.position.x)
	# mouse arraste
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_set_player_x(event.position.x)

func _set_player_x(x: float) -> void:
	player_pos.x = clamp(x, PLAYER_RADIUS, screen_size.x - PLAYER_RADIUS)

func _spawn_block() -> void:
	var width : float = randf_range(80.0, 200.0)
	var height : float = 30.0
	var x : float = randf_range(0.0, screen_size.x - width)
	var block = {
		"position": Vector2(x, -height),
		"size": Vector2(width, height),
		"speed": block_speed
	}
	blocks.append(block)

func _circle_rect_collision(circle_center: Vector2, radius: float, rect_pos: Vector2, rect_size: Vector2) -> bool:
	var nearest_x = clamp(circle_center.x, rect_pos.x, rect_pos.x + rect_size.x)
	var nearest_y = clamp(circle_center.y, rect_pos.y, rect_pos.y + rect_size.y)
	var dist = Vector2(circle_center.x - nearest_x, circle_center.y - nearest_y).length()
	return dist < radius

func _game_over() -> void:
	game_over = true
	game_over_label.text = "Fim de Jogo\nPontuação: %d\nToque para reiniciar" % int(score)
	game_over_label.visible = true
	game_over_label.position = screen_size * 0.5

func _restart() -> void:
	game_over = false
	blocks.clear()
	score = 0.0
	time_elapsed = 0.0
	block_spawn_interval = 1.5
	block_speed = 200.0
	player_pos = Vector2(screen_size.x * 0.5, screen_size.y - 80)
	game_over_label.visible = false
	score_label.text = "Pontuação: 0"
	queue_redraw()
