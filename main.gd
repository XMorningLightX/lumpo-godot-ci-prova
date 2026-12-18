extends Node2D
## Scena minima: mostra che l'export contiene un progetto eseguibile.


func _ready() -> void:
	var ghiande := Ghiande.raccogli(7, 5)
	var etichetta := Label.new()
	etichetta.text = "Lumpo ha %d ghiande, livello %d" % [ghiande, Ghiande.livello(ghiande)]
	etichetta.position = Vector2(24, 24)
	add_child(etichetta)
	print(etichetta.text)
