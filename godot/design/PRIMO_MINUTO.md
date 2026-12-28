# HALLUCINATION.EXE — primo minuto, nuova scaletta di lavoro

Questa è una nuova proposta di sceneggiatura, ricostruita dal GDD provvisorio: non è una trascrizione del documento dettagliato mancante. L'obiettivo è portare il giocatore dalla solitudine di una macchina alla prima responsabilità verso una persona. Inquadratura fissa, lingua del terminale inglese, tono amministrativo e intimo.

Il tempo sotto è il **tempo della sequenza**, non il tempo trascorso dal giocatore. A 00:20 si ferma fino alla conferma; la durata reale quindi è 58 secondi più l'attesa. A 00:58 il gioco attende una decisione senza un limite di tempo.

| Tempo | Immagine e azione | Testo / intenzione |
|---|---|---|
| 00:00 | Quasi buio. Il CRT è l'unica interfaccia leggibile. | `HALLUCINATION.EXE / CIVIL IMAGE BUREAU` |
| 00:04 | Il terminale prosegue il caricamento. | `INITIALISING HUMAN RECONSTRUCTION SYSTEM...` |
| 00:08 | Prima diagnosi. | `EMPATHY ... MISSING` |
| 00:11 | Seconda diagnosi. | `DESIRE ... MISSING` |
| 00:14 | Terza diagnosi. | `CONSENT ... MISSING` |
| 00:17 | La macchina tratta una mancanza morale come un problema tecnico risolto. | `These modules are not required for operation.` |
| 00:20 | Appare il pulsante `I AM STILL HERE`. La sequenza aspetta. | `OPERATOR: ARE YOU STILL PRESENT?` |
| Dopo la conferma, 00:22 | Il pulsante scompare. La macchina registra la presenza come un dato. | `Presence recorded. Thank you for remaining.` |
| 00:21–00:48 | La luce cresce lentamente e rivela scrivania, CRT, armadio e stampante. | La stanza sembra ricostruita da memoria incompleta. |
| 00:27 | Il sistema dichiara di ricostruire il luogo. | `Restoring workspace from available memories...` |
| 00:33 | La sicurezza burocratica incontra un'incertezza. | `One room found. Confidence: insufficient.` |
| 00:39 | Il sistema cerca il soggetto. | `Locating SUBJECT 0001...` |
| 00:45 | Annuncia il ritrovamento di una fotografia. | `A photograph has been recovered.` |
| 00:51 | Una frase introduce la possibilità che la ricostruzione sia falsa. | `The subject may not recognise this image.` |
| 00:58 | Il terminale mostra il ritratto originale e tre pulsanti: `APPROVE`, `REJECT`, `LEAVE UNRESOLVED`. Non c'è risposta corretta dichiarata. | Il sistema domanda se la ricostruzione sia accettabile. |

## Dopo la prima decisione

La scelta è definitiva per questa sessione. Il ritratto passa da ORIGINAL a APPROVED, CORRECTED o UNRESOLVED e il sistema risponde. A sinistra la stampante fa avanzare una copia della fotografia con il medesimo esito. Sotto il ritratto compare la dicitura «COPY 1 OF 1 / DO NOT DUPLICATE».

## Esame reciproco

Il tempo è relativo alla prima decisione. Qualunque esito porta al secondo dossier.

| Tempo | Evento |
| --- | --- |
| 0–1,23 s | La stampante emette la copia definitiva del ritratto 0001. |
| 3,60 s | Il terminale archivia la conferma di presenza come dichiarazione del Soggetto 0002. Il Soggetto 0001 viene assegnato alla revisione dell'operatore. |
| 3,60–5,25 s | La luce cala, la vista si avvicina al CRT e le due manopole si aprono. Gli occhi reagiscono al puntatore. |
| Da 5,25 s | Il sistema richiede immobilità. Spostare il puntatore oltre la soglia di tolleranza fa ripartire il conteggio. Dopo 3 secondi di immobilità compare «CONSENT ........ INFERRED». |

La macchina trasforma il consenso, dichiarato mancante all'avvio, in una deduzione arbitraria. La scena non raccoglie immagini del giocatore.

## Modulo 04-B

Dopo «CONSENT ........ INFERRED» trascorrono 1,8 secondi. Il giocatore può contestare la decisione. Per presentare il ricorso deve confermare «I AM STILL HERE». Il pulsante occupa lo stesso spazio della domanda di presenza posta al secondo 20. Il sistema aspetta il clic senza limiti di tempo.

| Tempo dal clic | Evento |
| --- | --- |
| 0,128 s | Primo scatto. La frase diventa «REQUEST TO REMAIN». Il timbro lo approva. «END OF SHIFT ......... REMOVED». |
| 2,127 s | Scatta il contattore. Scompaiono le pareti e la camera arretra. |
| 2,127–7,977 s | Si accendono altre 129 postazioni. Ogni monitor ripete il volto del Soggetto 0001. Il grande occhio segue il puntatore. |
| Dopo 7,977 s | Il giocatore può rivedere la decisione con il tasto destro. |

## Stato della realizzazione

La sequenza temporale, il blocco per la presenza, la rivelazione progressiva della stanza, le tre scelte, la stampa, l’esame reciproco e il ricorso sono implementati nel progetto Godot. Il ritratto è una fotografia fittizia generata per il gioco. Le sue trasformazioni sono ancora provvisorie. Il ricorso ha un ambiente sonoro e un effetto meccanico. Le voci e il sonoro dell’avvio restano da realizzare. La luce cresce mentre CRT, scrivania, armadio, stampante e documenti appaiono in momenti distinti. Il gioco dopo il ricorso e la vertical slice di dieci minuti sono ancora da costruire.
