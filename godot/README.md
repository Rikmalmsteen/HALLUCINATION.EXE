# HALLUCINATION.EXE — postazione 04

**Prova pixel art** · [Animazione dell'Osservatore](../Pixel/animazione.mp4) · [Video della transizione](../Pixel/observer.mp4) · [L'Osservatore](../Pixel/scena-155.png)

Dopo la rivelazione della sala, attendi quattro secondi. La vista 3D si scompone e appare l'Osservatore, tratto dal bestiario. Il pulsante CONTINUA fa avanzare il dialogo. Un effetto in tempo reale anima la palpebra, il riflesso dell'occhio e la luce del terminale sull'illustrazione 2D. Il corpo rimane statico. La sequenza si conclude con il dossier 0002. Il primo video è muto e monta le schermate corrette del dialogo dopo la transizione registrata nel gioco.

![La postazione in Godot alla comparsa del ritratto](../Office/original.png)

**Il ricorso** · [Video con audio](../Appeal/shift.mp4) · [Modulo](../Appeal/form.png) · [Timbro](../Appeal/stamp.png) · [Sala](../Appeal/hall.png)

**Esame reciproco** · [Video per telefono](../Watch/subject-0002.mp4) · [Gli occhi](../Watch/eyes.png) · [Il verdetto](../Watch/consent.png)

**Ufficio** · [Video per telefono](../Office/postazione-04.mp4) · [Scena Blender completa](../Office/Ufficio-CIB.blend) · [Stampante e bacheca](../Office/stampante.png) · [Archivio](../Office/archivio.png)

**In gioco** · [Presenza](../Office/presence.png) · [Dossier](../Office/dossier.png) · [APPROVE](../Office/approved.png) · [REJECT](../Office/corrected.png) · [LEAVE UNRESOLVED](../Office/unresolved.png)

Il video dell’ufficio mostra una partita di prova in Godot, dalla conferma di presenza alla stampa. La ricostruzione della stanza è accelerata. La sequenza è muta.

**Scrivania** · [Tre quarti](../Desk/tre-quarti.png) · [Frontale](../Desk/frontale.png) · [Dall'alto](../Desk/piano.png) · [Timbro e registro](../Desk/timbro.png)

**CRT** · [Tre quarti](../CRT/tre-quarti.png) · [Frontale](../CRT/frontale.png) · [Profilo](../CRT/profilo.png)

## Giocare la sequenza

Apri `project.godot` in Godot 4.7 e premi F5. Al secondo 20 la macchina aspetta il clic su **I AM STILL HERE**. La stanza emerge e il campo si allarga dalla stessa posizione. Al secondo 58, più il tempo di attesa, il CRT mostra il ritratto e tre scelte. **Il tasto destro** alterna la vista della scrivania e il primo piano del vetro dopo la comparsa della scocca. Il tasto sinistro seleziona un pulsante.

Dopo la decisione, la stampante produce una copia della fotografia con lo stesso trattamento mostrato sul CRT e l'esito registrato. Il foglio avanza per 1,23 secondi. Se stai usando il primo piano, premi il tasto destro per rivedere la stanza. Riavvia la scena per esplorare gli altri esiti.

## Esame reciproco

3,6 secondi dopo la scelta la macchina apre il dossier 0002. Ora il soggetto è l’operatore. La frase «I AM STILL HERE» vale come dichiarazione agli atti e il Soggetto 0001 diventa l’esaminatore. Le manopole si aprono con un breve sfasamento. Muovi il puntatore per spostare lo sguardo e azzerare la misura di immobilità. Il tasto destro alterna la stanza e il primo piano degli occhi.

Dopo tre secondi di immobilità il terminale deduce il consenso. Il verdetto sul Soggetto 0001 resta quello stampato. I movimenti successivi continuano a guidare gli occhi. La sagoma è disegnata in Godot e reagisce alle coordinate del puntatore nella finestra. Non vengono usati fotocamera o microfono.

Il filmato di questa scena è una cattura muta con movimenti del mouse simulati. `inspection.gd` posiziona due superfici convesse sulle manopole in base ai valori di `build_workstation.py`. `inspection.gdshader` disegna iridi e palpebre e `operator_file.gd` disegna il secondo dossier. Gli occhi appaiono solo in Godot.

## Il ricorso

Quando il terminale deduce il consenso, attendi 1,8 secondi. Il modulo 04-B riconosce il diritto di contestare la decisione. Puoi aspettare senza limiti. Per procedere, conferma di nuovo **I AM STILL HERE**. La macchina interpreta la frase come richiesta di restare al lavoro. Sulla pratica compare **APPROVED** e l'orario di uscita viene cancellato. La prima scelta sul ritratto resta invariata.

La camera arretra per mostrare la sala. Quando termina il movimento, il tasto destro alterna il primo piano della decisione e la sala. Sposta il puntatore per cambiare lo sguardo dell'occhio sulla parete.

La scena usa Godot 4.7. Il codice in `scripts/appeal.gd` coordina le luci, il suono e la camera. `scripts/registry_hall.gd` costruisce l'architettura e istanzia 129 postazioni semplificate con una sola MultiMesh. La postazione centrale conserva il modello Blender. Le altre sono elementi scenici. Lo shader `registry.gdshader` riutilizza la fotografia del Soggetto 0001 e disegna occhio e stendardi. La sala esiste solo nel gioco.

Il ronzio e i relè in `assets/appeal` provengono da una registrazione generata con Sound per questa scena. Il video è una cattura diretta in Godot con un clic e movimenti simulati, a 12 fotogrammi al secondo. Parte poco prima dell'apertura del modulo e include l'audio di gioco.

## Modificare l'ufficio

Apri [office.blend](art/source/office.blend) in Blender 4.3.2. I tre sorgenti nella cartella `art/source` sono indipendenti. [Ufficio-CIB.blend](../Office/Ufficio-CIB.blend) riunisce stanza, scrivania e CRT, con texture incorporate, telecamera e luci di studio. Il comando qui sotto rigenera e sovrascrive questa copia. Il vetro riceve il terminale solo in Godot. Le modifiche alla scena completa rimangono in quella copia.

```sh
blender -b --python-exit-code 1 -P tools/assemble_office.py -- ../Office/Ufficio-CIB.blend
```

Per aggiornare il gioco, modifica il sorgente del singolo elemento. Conserva i nomi delle raccolte di `office.blend`. L'esportatore ne ricava otto mesh per un totale di 40 938 triangoli. Calcola le ombre di contatto sui vertici dei mobili e incorpora le quattro texture nel GLB. Se sposti la lampada, aggiorna anche la posizione dell'alone in `scripts/office.gd`.

| Raccolta | Comparsa | Contenuto |
| --- | --- | --- |
| Shell | 21 s | Intonaco, battiscopa, tubi e scatola elettrica |
| Chair | 27 s | Schienale in primo piano |
| Fluorescent | 31 s | Plafoniera sospesa e due tubi |
| FilingCabinet | 34 s | Schedario, scatole, vaso e pianta |
| Printer | 39 s | Mobile, stampante e carta a modulo continuo |
| NoticeBoard | 43 s | Bacheca, moduli, pianta e fotografia |
| Records | 46 s | Registri rilegati |
| Printout | Alla scelta | Foglio curvo con le coordinate UV per lo scorrimento della copia |

La carta in uscita ha un materiale assegnato da Godot. Un secondo SubViewport si aggiorna una sola volta e usa la stessa classe `portrait.gd` del monitor. Il testo e le perforazioni sono disegnati da `receipt.gd`. Il foglio resta nascosto nella copia Blender di insieme.

Per esportare il sorgente, rigenerare le viste di dettaglio in Cycles e importare le modifiche, esegui dalla cartella `godot` i comandi seguenti.

```sh
blender -b art/source/office.blend --python-exit-code 1 -P tools/export_office.py
blender -b art/source/office.blend --python-exit-code 1 -P tools/render_office.py -- ../Office
godot --headless --path . --import
```

Solo per ricostruire il sorgente da zero, usa i comandi seguenti con NumPy, SciPy, Pillow e DejaVu Sans Mono. **Il secondo comando sovrascrive office.blend**. Riesegui l'esportazione se vuoi trasferire il risultato nel gioco.

```sh
python3 tools/office_surfaces.py ../office_maps
blender -b --python-exit-code 1 -P tools/build_office.py -- ../office_maps
```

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
godot --path . --audio-driver Dummy --script res://tests/crt_input.gd -- "$PWD/../Office"
```

Solo per ricostruire da zero il modello parametrico, esegui `blender -b --python-exit-code 1 -P tools/build_workstation.py` prima dell'esportazione. **Questo passaggio sovrascrive il file Blender**, incluse le modifiche manuali.

## Verifiche

```sh
godot --headless --path . --script res://tests/flow.gd
godot --headless --path . --script res://tests/crt_input.gd
godot --headless --path . --script res://tests/inspection.gd
godot --headless --path . --script res://tests/appeal.gd
```

Il primo test controlla la sequenza, la comparsa degli oggetti, il contatto con il piano, l’avanzamento della carta e il blocco dopo la scelta. Il secondo avanza il tempo della scena, proietta i pulsanti nella finestra, invia eventi del mouse e misura lo scarto in pixel nel terminale. Prova tutte e tre le decisioni, inclusa una in primo piano, e controlla i clic mancati fuori dal tubo. Il terzo verifica apertura degli occhi, inseguimento, interruzione e completamento del conteggio, zoom e conservazione della prima decisione. Il quarto controlla l’attesa del ricorso, la seconda conferma attraverso il vetro, il timbro, la sala e lo zoom finale su tutti e tre i percorsi.

## Confronto con il disegno

La vista di gioco è più frontale della reference per leggere il dossier. Le cassettiere e le targhette interpretano la zona sotto il piano, nascosta nel disegno. I fascicoli sono a sinistra per lasciare libero il registro a destra. La seconda maniglia, la pianta priva di ingresso e i numeri ripetuti sulle etichette sono errori intenzionali di ricostruzione. Il coperchio della stampante simula il plexiglas fumé con una superficie opaca riflettente. Le luci supplementari e l'alone della lampada aiutano a mantenere leggibile il terminale in modalità Compatibility. Gli arredi rimangono elementi scenici. La sequenza si conclude nella sala. Il sonoro è limitato al ronzio dalla prima decisione in poi e agli effetti del ricorso.

Il vetro è leggermente più ampio e il centro è meno bombato per conservare la leggibilità. Il dorso è più arrotondato e le feritoie hanno un fondo scuro chiuso. L'usura è procedurale, quindi la disposizione dei graffi differisce dal disegno. I render in studio usano Cycles. Nel gioco i riflessi sul tubo sono simulati dallo shader e l'occlusione del mobile è calcolata in esportazione.
