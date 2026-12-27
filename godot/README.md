# HALLUCINATION.EXE — postazione 04

[Vista a tre quarti](../CRT/tre-quarti.png) · [Frontale](../CRT/frontale.png) · [Profilo](../CRT/profilo.png)

![La postazione in Godot alla comparsa del ritratto](../CRT/original.png)

[Conferma di presenza](../CRT/presence.png) · [Dossier in primo piano](../CRT/dossier.png) · [Esito di REJECT](../CRT/verdict.png)

## Giocare la sequenza

Apri `project.godot` in Godot 4.7 e premi F5. Al secondo 20 la macchina aspetta il clic su **I AM STILL HERE**. La stanza emerge e il campo si allarga dalla stessa posizione. Al secondo 58, più il tempo di attesa, il CRT mostra il ritratto e tre scelte. **Il tasto destro** alterna la vista della scrivania e il primo piano del vetro dopo la comparsa della scocca. Il tasto sinistro seleziona un pulsante.

La decisione cambia il ritratto e fa comparire un segno sulla parete a destra. Riavvia la scena per esplorare gli altri esiti. La stanza è ancora provvisoria e gli agganci audio sono vuoti. Manopole e interruttori sono elementi scenici.

## Modificare la macchina

Apri `art/source/workstation.blend` in Blender 4.3.2. Le sei raccolte separano scocca, tubo, comandi, tastiera, ventilazione e cavo. La texture di usura è incorporata. Mantieni la mesh `Phosphor` con un solo materiale e le UV `Terminal` estese da 0 a 1. Il pulsante occupa la stessa regione UV usata per campionare il SubViewport a 768 × 576. Il cursore interseca i triangoli del vetro e interpola le UV del punto colpito.

Salva le modifiche e lancia dalla cartella `godot` i comandi seguenti. L'esportatore raggruppa i componenti statici e calcola l'oscuramento nelle fessure su una copia in memoria. Lascia intatto il sorgente. Il GLB fornito contiene 40 050 triangoli, di cui 1 152 sul vetro, e una texture condivisa da 1024 × 1024.

```sh
blender -b art/source/workstation.blend --python-exit-code 1 -P tools/export_workstation.py
godot --headless --path . --import
```

Per rigenerare le viste del modello e acquisire schermate dal gioco con un display grafico disponibile, usa questi comandi.

```sh
blender -b art/source/workstation.blend --python-exit-code 1 -P tools/render_workstation.py -- ../CRT
godot --path . --audio-driver Dummy --script res://tests/crt_input.gd -- "$PWD/../CRT"
```

Solo per ricostruire da zero il modello parametrico, esegui `blender -b --python-exit-code 1 -P tools/build_workstation.py` prima dell'esportazione. **Questo passaggio sovrascrive il file Blender**, incluse le modifiche manuali.

## Verifiche

```sh
godot --headless --path . --script res://tests/flow.gd
godot --headless --path . --script res://tests/crt_input.gd
```

Il primo test controlla la sequenza e il blocco dopo la scelta. Il secondo avanza il tempo della scena, proietta i pulsanti nella finestra, invia eventi del mouse e misura lo scarto in pixel nel terminale. Prova tutte e tre le decisioni, inclusa una in primo piano, e controlla i clic mancati fuori dal tubo.

## Confronto con il disegno

Il vetro è leggermente più ampio e il centro è meno bombato per conservare la leggibilità. Il dorso è più arrotondato e le feritoie hanno un fondo scuro chiuso. L'usura è procedurale, quindi la disposizione dei graffi differisce dal disegno. I render in studio usano Cycles. Nel gioco i riflessi sul tubo sono simulati dallo shader e l'occlusione del mobile è calcolata in esportazione.
