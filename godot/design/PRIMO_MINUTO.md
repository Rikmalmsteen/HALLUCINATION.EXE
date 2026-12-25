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

La scelta è definitiva per questa sessione. Il ritratto passa da ORIGINAL a APPROVED, CORRECTED o UNRESOLVED; compare un segno colorato sulla parete e cambia la risposta del sistema. Questa reazione è un segnaposto della stanza-memoria, non ancora una trasformazione narrativa completa.

## Stato della realizzazione

La sequenza temporale, il blocco per la presenza, la rivelazione progressiva della stanza e le tre scelte sono implementati nel progetto Godot. Il ritratto è una fotografia fittizia generata per il gioco; le sue trasformazioni restano provvisorie; le trasformazioni della stanza sono provvisorie. Gli agganci audio esistono ma non hanno ancora suoni o voce. La luce cresce mentre CRT, scrivania, armadio, stampante e documenti appaiono in momenti distinti. Il gioco dopo la prima scelta e la vertical slice di dieci minuti sono ancora da costruire.
