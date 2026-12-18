class_name Ghiande
extends RefCounted
## Logica pura giocattolo: Lumpo raccoglie ghiande, sale di livello.
## Nessuna scena, nessun file, nessuna rete: solo funzioni testabili.

const GHIANDE_PER_LIVELLO := 10


static func raccogli(attuali: int, trovate: int) -> int:
	return maxi(attuali, 0) + maxi(trovate, 0)


static func livello(ghiande: int) -> int:
	return 1 + maxi(ghiande, 0) / GHIANDE_PER_LIVELLO


static func mancano_al_prossimo_livello(ghiande: int) -> int:
	var resto := maxi(ghiande, 0) % GHIANDE_PER_LIVELLO
	return GHIANDE_PER_LIVELLO - resto if resto != 0 else GHIANDE_PER_LIVELLO


## Velocita' di caduta in pixel al secondo: cresce col livello, con tetto.
static func velocita_caduta(livello_attuale: int) -> float:
	return minf(150.0 + float(maxi(livello_attuale, 1) - 1) * 40.0, 430.0)


## Secondi tra una ghianda e la prossima: cala col livello, con pavimento.
static func intervallo_spawn(livello_attuale: int) -> float:
	return maxf(0.85 - float(maxi(livello_attuale, 1) - 1) * 0.07, 0.35)
