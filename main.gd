extends Node2D
## Lumpo raccoglie ghiande: mini-gioco giocattolo del laboratorio CI.
## Nessuna rete, nessun file, nessun salvataggio: solo input locale e disegno.
## Logica pura in scripts/ghiande.gd, coperta dai test GUT.

const LARGHEZZA := 640.0
const ALTEZZA := 360.0
const SUOLO_Y := 318.0
const DURATA_PARTITA := 60.0
const VELOCITA_LUMPO := 340.0

enum Stato { PRONTO, GIOCO, FINE }

var stato: Stato = Stato.PRONTO
var ghiande := 0
var migliore := 0
var tempo_rimasto := DURATA_PARTITA
var lumpo_x := LARGHEZZA / 2.0
var direzione := 1
var timer_spawn := 0.0
var ghiande_in_caduta: Array[Vector2] = []
var rng := RandomNumberGenerator.new()

var etichetta_hud: Label
var etichetta_messaggio: Label
var pulsante: Button


func _ready() -> void:
	rng.randomize()
	etichetta_hud = _crea_etichetta(Vector2(16, 10), 22)
	etichetta_messaggio = _crea_etichetta(Vector2(0, 110), 30)
	etichetta_messaggio.size = Vector2(LARGHEZZA, 90)
	etichetta_messaggio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pulsante = Button.new()
	pulsante.text = "Inizia"
	pulsante.custom_minimum_size = Vector2(180, 52)
	pulsante.position = Vector2(LARGHEZZA / 2.0 - 90.0, 228)
	pulsante.add_theme_font_size_override("font_size", 24)
	pulsante.pressed.connect(_inizia_partita)
	add_child(pulsante)
	_aggiorna_hud()
	etichetta_messaggio.text = "Lumpo raccoglie ghiande\nMuovilo con frecce, mouse o dito"


func _crea_etichetta(posizione: Vector2, dimensione: int) -> Label:
	var etichetta := Label.new()
	etichetta.position = posizione
	etichetta.add_theme_font_size_override("font_size", dimensione)
	etichetta.add_theme_color_override("font_color", Color(0.12, 0.16, 0.1))
	add_child(etichetta)
	return etichetta


func _inizia_partita() -> void:
	ghiande = 0
	tempo_rimasto = DURATA_PARTITA
	timer_spawn = 0.0
	lumpo_x = LARGHEZZA / 2.0
	ghiande_in_caduta.clear()
	stato = Stato.GIOCO
	pulsante.visible = false
	etichetta_messaggio.text = ""
	_aggiorna_hud()
	queue_redraw()


func _process(delta_grezzo: float) -> void:
	var delta := minf(delta_grezzo, 0.05)
	if stato != Stato.GIOCO:
		return
	tempo_rimasto -= delta
	if tempo_rimasto <= 0.0:
		tempo_rimasto = 0.0
		_fine_partita()
		return
	_muovi_con_tastiera(delta)
	timer_spawn -= delta
	if timer_spawn <= 0.0:
		ghiande_in_caduta.append(Vector2(rng.randf_range(28.0, LARGHEZZA - 28.0), 64.0))
		timer_spawn = Ghiande.intervallo_spawn(Ghiande.livello(ghiande))
	var velocita := Ghiande.velocita_caduta(Ghiande.livello(ghiande))
	for i in range(ghiande_in_caduta.size() - 1, -1, -1):
		ghiande_in_caduta[i].y += velocita * delta
		var p := ghiande_in_caduta[i]
		if p.y >= SUOLO_Y - 34.0 and absf(p.x - lumpo_x) <= 46.0:
			ghiande = Ghiande.raccogli(ghiande, 1)
			ghiande_in_caduta.remove_at(i)
		elif p.y > SUOLO_Y + 6.0:
			ghiande_in_caduta.remove_at(i)
	_aggiorna_hud()
	queue_redraw()


func _muovi_con_tastiera(delta: float) -> void:
	var asse := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		asse -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		asse += 1.0
	if asse != 0.0:
		direzione = int(signf(asse))
		lumpo_x = clampf(lumpo_x + asse * VELOCITA_LUMPO * delta, 42.0, LARGHEZZA - 42.0)


func _input(evento: InputEvent) -> void:
	if stato != Stato.GIOCO:
		return
	if evento is InputEventMouseMotion:
		_sposta_verso((evento as InputEventMouseMotion).position.x)
	elif evento is InputEventScreenDrag:
		_sposta_verso((evento as InputEventScreenDrag).position.x)
	elif evento is InputEventScreenTouch and (evento as InputEventScreenTouch).pressed:
		_sposta_verso((evento as InputEventScreenTouch).position.x)


func _sposta_verso(x: float) -> void:
	var nuova_x := clampf(x, 42.0, LARGHEZZA - 42.0)
	if not is_equal_approx(nuova_x, lumpo_x):
		direzione = 1 if nuova_x > lumpo_x else -1
	lumpo_x = nuova_x
	queue_redraw()


func _fine_partita() -> void:
	stato = Stato.FINE
	migliore = maxi(migliore, ghiande)
	etichetta_messaggio.text = "Tempo scaduto!\nGhiande: %d · Livello %d · Migliore: %d" % [
		ghiande, Ghiande.livello(ghiande), migliore
	]
	pulsante.text = "Rigioca"
	pulsante.visible = true
	_aggiorna_hud()
	queue_redraw()


func _aggiorna_hud() -> void:
	etichetta_hud.text = "Ghiande %d · Livello %d · Tempo %ds" % [
		ghiande, Ghiande.livello(ghiande), int(ceil(tempo_rimasto))
	]


func _draw() -> void:
	draw_rect(Rect2(0, 0, LARGHEZZA, ALTEZZA), Color(0.62, 0.78, 0.88))
	draw_circle(Vector2(120, 330), 190.0, Color(0.55, 0.72, 0.45))
	draw_circle(Vector2(540, 340), 210.0, Color(0.48, 0.68, 0.4))
	draw_rect(Rect2(0, SUOLO_Y, LARGHEZZA, ALTEZZA - SUOLO_Y), Color(0.36, 0.55, 0.3))
	_disegna_albero(Vector2(64, SUOLO_Y))
	_disegna_albero(Vector2(LARGHEZZA - 64.0, SUOLO_Y))
	_disegna_albero(Vector2(LARGHEZZA / 2.0, SUOLO_Y - 8.0))
	for p in ghiande_in_caduta:
		_disegna_ghianda(p)
	_disegna_lumpo(Vector2(lumpo_x, SUOLO_Y - 32.0))


func _disegna_albero(base: Vector2) -> void:
	draw_rect(Rect2(base.x - 7.0, base.y - 86.0, 14, 86), Color(0.42, 0.29, 0.18))
	draw_circle(base + Vector2(0, -116), 46.0, Color(0.24, 0.48, 0.26))
	draw_circle(base + Vector2(-34, -88), 34.0, Color(0.3, 0.55, 0.3))
	draw_circle(base + Vector2(34, -88), 34.0, Color(0.3, 0.55, 0.3))


func _disegna_ghianda(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 5), 11.0, Color(0.72, 0.48, 0.22))
	draw_colored_polygon(
		PackedVector2Array([p + Vector2(-12, 0), p + Vector2(12, 0), p + Vector2(0, -13)]),
		Color(0.45, 0.3, 0.16)
	)
	draw_line(p + Vector2(0, -12), p + Vector2(4, -19), Color(0.35, 0.22, 0.12), 3.0)


func _disegna_lumpo(centro: Vector2) -> void:
	var d := float(direzione)
	var marrone := Color(0.45, 0.32, 0.22)
	var marrone_scuro := Color(0.33, 0.22, 0.15)
	for dx in [-26.0, -10.0, 14.0, 28.0]:
		draw_rect(Rect2(centro.x + dx - 4.0, centro.y + 16.0, 8, 16), marrone_scuro)
	draw_circle(centro, 30.0, marrone)
	draw_circle(centro + Vector2(30.0 * d, -8.0), 21.0, marrone)
	draw_colored_polygon(
		PackedVector2Array([
			centro + Vector2(18.0 * d, -24.0),
			centro + Vector2(30.0 * d, -38.0),
			centro + Vector2(34.0 * d, -20.0),
		]),
		marrone_scuro
	)
	draw_circle(centro + Vector2(48.0 * d, -2.0), 11.0, Color(0.78, 0.58, 0.45))
	draw_circle(centro + Vector2(52.0 * d, -2.0), 3.0, marrone_scuro)
	draw_line(
		centro + Vector2(42.0 * d, 8.0), centro + Vector2(50.0 * d, -2.0),
		Color(0.95, 0.92, 0.82), 3.0
	)
	draw_circle(centro + Vector2(34.0 * d, -14.0), 3.5, Color(0.08, 0.06, 0.05))
	draw_line(
		centro + Vector2(-29.0 * d, -8.0), centro + Vector2(-40.0 * d, 4.0),
		marrone_scuro, 4.0
	)
