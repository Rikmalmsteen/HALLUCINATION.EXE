# HALLUCINATION.EXE — prima vertical slice

Aprire `project.godot` con Godot 4 e avviare la scena principale (F6/F5). La telecamera è fissa: attendere la richiesta di presenza e fare clic su «I AM STILL HERE»; dopo circa un minuto complessivo di sequenza attiva, scegliere una delle tre decisioni direttamente sul CRT. Il tempo passato in attesa della conferma si aggiunge alla durata. La decisione è definitiva per la sessione; riavviare per provare gli altri esiti. La comparsa del pannello sulla parete a destra segnala la reazione dell'ufficio.

La stanza, il ritratto e il testo sono placeholder originali: i blocchi 3D con nomi descrittivi possono essere sostituiti da moduli modellati in Blender. `scripts/audio_hooks.gd` espone stream opzionali per boot, stampante, terminale e voce corrotta; sono intenzionalmente vuoti. Il terminale usa un SubViewport applicato a un piano 3D, con input del mouse proiettato sullo schermo. La logica della decisione, il ritratto e lo stato della stanza sono separati.

Per verificare automaticamente il flusso:

```sh
godot --headless --path . --script res://tests/flow.gd
```

Il CRT è un modello Blender separato: `art/source/workstation.blend` è modificabile; `assets/workstation/workstation.glb` è usato nel gioco. Lo script `tools/build_workstation.py` rigenera entrambi con Blender. Il modello è una prima interpretazione low-poly della reference, senza texture di usura definitive.
