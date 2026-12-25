# HALLUCINATION.EXE — prima vertical slice

Aprire `project.godot` con Godot 4 e avviare la scena principale (F6/F5). La telecamera è fissa: attendere circa 58 secondi, quindi fare clic su una delle tre decisioni direttamente sullo schermo del CRT. La decisione è definitiva per la sessione; riavviare per provare gli altri esiti. La comparsa del pannello sulla parete a destra segnala la reazione dell'ufficio.

La stanza, il ritratto e il testo sono placeholder originali: i blocchi 3D con nomi descrittivi possono essere sostituiti da moduli modellati in Blender. `scripts/audio_hooks.gd` espone stream opzionali per boot, stampante, terminale e voce corrotta; sono intenzionalmente vuoti. Il terminale usa un SubViewport applicato a un piano 3D, con input del mouse proiettato sullo schermo. La logica della decisione, il ritratto e lo stato della stanza sono separati.

Per verificare automaticamente il flusso:

```sh
godot --headless --path . --script res://tests/flow.gd
```
