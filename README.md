# Lumpo raccoglie ghiande — laboratorio CI Godot

Repository giocattolo pubblica per studiare in pratica, da Muse, la catena completa:

**test GUT headless → export Linux/Web/Android → GitHub Pages → release APK debug scaricabile**, con Godot 4.7.2 in GitHub Actions.

Il gioco: muovi Lumpo il cinghiale con frecce, mouse o dito e raccogli le ghiande che cadono. 60 secondi, livello ogni 10 ghiande, caduta sempre più veloce. Nessuna rete, nessun salvataggio, nessun dato personale.

Non è *Il Viandante dei Mondi*: nessun codice, asset, dato o segreto di quel progetto. Logica pura in `scripts/ghiande.gd`, test GUT in `test/test_ghiande.gd`, scena e disegno in `main.gd`.

Giocabile nel browser: https://xmorninglightx.github.io/lumpo-godot-ci-prova/

## Sicurezza, scelte deliberate

- Immagine `barichello/godot-ci:4.7.2` fissata a digest SHA-256; azioni GitHub fissate a commit completo; GUT 9.7.1 scaricato in CI a commit fissato, non vendorizzato.
- Permessi workflow minimi; checkout senza credenziali persistite (`persist-credentials: false`).
- Pages pubblica solo dopo test GUT verdi; la CI fallisce se GUT non esegue nessun test ("Nothing was run").
- APK Android **debug**, firmato con il keystore di debug pubblico e condiviso del container: solo prova sul proprio telefono, mai distribuzione o Play Store. La firma release richiede keystore proprio nei GitHub Secrets.
- La CI verifica firma APK (`apksigner`) e assenza di permessi Android (`aapt2 dump permissions`): il gioco non deve chiedere nessun permesso.
- Nessun segreto nella repository; `*.keystore` e `*.jks` in `.gitignore`.
- Nessun `upload-artifact` generico (quota storage artefatti piena): dimensioni e SHA-256 degli export nel riepilogo run; APK scaricabile solo da release manuale dedicata, con file `.sha256` accanto.

## Prima di installare l'APK

1. Scaricalo solo dalla release di questa repository.
2. Confronta dimensione e SHA-256 con quelli scritti nella release.
3. Se Android chiede permessi (contatti, posizione, file, microfono) fermati: non è l'APK atteso.
4. Concedi l'installazione da quella sorgente solo temporaneamente, poi revocala; disinstalla dopo la prova.
