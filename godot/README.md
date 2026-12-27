# HALLUCINATION.EXE — postazione 04

![La postazione in Godot alla comparsa del ritratto](../Desk/original.png)

**Scrivania** · [Tre quarti](../Desk/tre-quarti.png) · [Frontale](../Desk/frontale.png) · [Dall'alto](../Desk/piano.png) · [Timbro e registro](../Desk/timbro.png)

**In gioco** · [Conferma di presenza](../Desk/presence.png) · [Primo piano](../Desk/dossier.png) · [Esito di REJECT](../Desk/corrected.png)

**CRT** · [Tre quarti](../CRT/tre-quarti.png) · [Frontale](../CRT/frontale.png) · [Profilo](../CRT/profilo.png)

## Giocare la sequenza

Apri `project.godot` in Godot 4.7 e premi F5. Al secondo 20 la macchina aspetta il clic su **I AM STILL HERE**. La stanza emerge e il campo si allarga dalla stessa posizione. Al secondo 58, più il tempo di attesa, il CRT mostra il ritratto e tre scelte. **Il tasto destro** alterna la vista della scrivania e il primo piano del vetro dopo la comparsa della scocca. Il tasto sinistro seleziona un pulsante.

La decisione cambia il ritratto e fa comparire un segno sulla parete a destra. Riavvia la scena per esplorare gli altri esiti. La stanza è ancora provvisoria e gli agganci audio sono vuoti. Manopole e interruttori sono elementi scenici.

## Modificare la scrivania

Apri [desk.blend](art/source/desk.blend) in Blender 4.3.2. La raccolta `Desk` contiene il piano e le due cassettiere. In `Stationery` ogni oggetto ha un proprio punto di controllo per spostare insieme i pezzi che lo compongono. I quattro file delle texture sono incorporati.

Dalla directory `godot` puoi esportare le modifiche, importarle nel gioco e rigenerare le viste in studio.

```sh
blender -b art/source/desk.blend --python-exit-code 1 -P tools/export_desk.py
godot --headless --path . --import
blender -b art/source/desk.blend --python-exit-code 1 -P tools/render_desk.py -- ../Desk
```

L'esportazione accorpa una copia in due mesh per un totale di 24 054 triangoli. In Godot il mobile emerge a 27 secondi e gli oggetti a 46. Lo script di importazione genera i livelli di dettaglio delle texture per ridurre lo sfarfallio della stampa e delle venature. La spia colora il legno con una luce locale supplementare.

Per ricostruire da zero le superfici servono NumPy, SciPy, Pillow e i font DejaVu Sans Mono. Il secondo comando **sovrascrive il modello Blender**. Dopo la ricostruzione esegui l'esportazione descritta sopra.

```sh
python3 tools/desk_surfaces.py ../desk_maps
blender -b --python-exit-code 1 -P tools/build_desk.py -- ../desk_maps
```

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
godot --path . --audio-driver Dummy --script res://tests/crt_input.gd -- "$PWD/../Desk"
```

Solo per ricostruire da zero il modello parametrico, esegui `blender -b --python-exit-code 1 -P tools/build_workstation.py` prima dell'esportazione. **Questo passaggio sovrascrive il file Blender**, incluse le modifiche manuali.

## Verifiche

```sh
godot --headless --path . --script res://tests/flow.gd
godot --headless --path . --script res://tests/crt_input.gd
```

Il primo test controlla la sequenza, la comparsa degli oggetti, il contatto con il piano e il blocco dopo la scelta. Il secondo avanza il tempo della scena, proietta i pulsanti nella finestra, invia eventi del mouse e misura lo scarto in pixel nel terminale. Prova tutte e tre le decisioni, inclusa una in primo piano, e controlla i clic mancati fuori dal tubo.

## Confronto con il disegno

La vista di gioco è più frontale della reference per leggere il dossier. Le cassettiere e le targhette interpretano la zona sotto il piano, nascosta nel disegno. I fascicoli sono a sinistra per lasciare libero il registro a destra. Timbro, fogli e cassetti sono statici.

Il vetro è leggermente più ampio e il centro è meno bombato per conservare la leggibilità. Il dorso è più arrotondato e le feritoie hanno un fondo scuro chiuso. L'usura è procedurale, quindi la disposizione dei graffi differisce dal disegno. I render in studio usano Cycles. Nel gioco i riflessi sul tubo sono simulati dallo shader e l'occlusione del mobile è calcolata in esportazione.
