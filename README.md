# Lumpo Ghiande — Prova C: Godot CI + GUT

Repository giocattolo creata per studiare in pratica, da Muse, la catena:

**test GUT headless → export Linux → export Web**, con Godot 4.7.2 in GitHub Actions.

Non è *Il Viandante dei Mondi*: nessun codice, asset, dato o segreto di quel progetto. Logica pura di esempio (`scripts/ghiande.gd`), 4 test GUT (`test/test_ghiande.gd`), scena minima.

## Scelte deliberate

- Immagine `barichello/godot-ci:4.7.2` (godot-ci, MIT): stessa versione Godot del progetto principale di Giulio, template di export inclusi.
- GUT 9.7.1 (MIT), versione per Godot 4.7.x, scaricato in CI a commit fissato `aeb5d4f3f7f0a6c9b5e178876d6c99b791fda605`, non vendorizzato.
- Nessun `upload-artifact`: la quota storage artefatti Actions dell'account è già piena per altri progetti. La CI verifica esistenza, dimensione e SHA-256 degli export e li scrive nel log e nel riepilogo della run.
- Nessun segreto, nessuna pubblicazione, nessun deploy: la prova finisce dentro il runner.
- Il workflow fallisce se GUT non esegue nessun test ("Nothing was run"), perché un verde senza test è un falso verde.

## Come si legge l'esito

Nella run GitHub Actions: job `test-export`, passi *Test GUT*, *Export Linux*, *Export Web*, *Verifica export*. Il riepilogo mostra numero di test, file prodotti, dimensioni e hash.
