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
