extends GutTest
## Test GUT sulla logica pura. Se GUT non trova test, la CI deve fallire:
## il workflow controlla anche che l'output non dica "Nothing was run".


func test_raccogli_somma() -> void:
	assert_eq(Ghiande.raccogli(7, 5), 12)


func test_raccogli_ignora_negativi() -> void:
	assert_eq(Ghiande.raccogli(-3, 4), 4)
	assert_eq(Ghiande.raccogli(4, -9), 4)


func test_livello_cresce_ogni_dieci() -> void:
	assert_eq(Ghiande.livello(0), 1)
	assert_eq(Ghiande.livello(9), 1)
	assert_eq(Ghiande.livello(10), 2)
	assert_eq(Ghiande.livello(25), 3)


func test_mancano_al_prossimo_livello() -> void:
	assert_eq(Ghiande.mancano_al_prossimo_livello(0), 10)
	assert_eq(Ghiande.mancano_al_prossimo_livello(7), 3)
	assert_eq(Ghiande.mancano_al_prossimo_livello(10), 10)


func test_velocita_caduta_cresce_con_tetto() -> void:
	assert_eq(Ghiande.velocita_caduta(1), 150.0)
	assert_eq(Ghiande.velocita_caduta(3), 230.0)
	assert_eq(Ghiande.velocita_caduta(99), 430.0)
	assert_eq(Ghiande.velocita_caduta(0), 150.0)


func test_intervallo_spawn_cala_con_pavimento() -> void:
	assert_almost_eq(Ghiande.intervallo_spawn(1), 0.85, 0.001)
	assert_almost_eq(Ghiande.intervallo_spawn(3), 0.71, 0.001)
	assert_almost_eq(Ghiande.intervallo_spawn(99), 0.35, 0.001)
