# Specifica App Flutter - Quiz Game LAN da Campeggio

## 1. Sintesi

Dal materiale nello zip emerge un backend gia impostato come motore real-time per un quiz offline in LAN. L'idea forte e questa: un PC, mini-PC o laptop fa da server nella rete Wi-Fi locale del campeggio; gli smartphone dei giocatori si collegano alla stessa rete e usano l'app Flutter come pulsantiera e schermo di gioco.

Il backend attuale e pensato per essere molto reattivo:

- WebSocket raw su `ws://<IP_SERVER>:8080/quiz-ws`.
- Redis per ordinare le risposte con timestamp server.
- Script Lua atomico per evitare doppie risposte e race condition.
- Modalita "valutazione a cascata": vince il primo in coda che ha dato la risposta corretta.
- Limite ragionevole: circa 30 giocatori nella stessa stanza.

Per trasformarlo in una vera app mobile serve costruire il client Flutter e completare alcuni pezzi applicativi intorno al motore real-time: domande, opzioni, nomi giocatori, classifica, schermata host, riconnessione e UX adatta a smartphone usati all'aperto.

## 2. Obiettivo Prodotto

Creare un'app Flutter unica con due modalita:

- **Giocatore**: entra nella stanza, vede la domanda o le opzioni, risponde da smartphone, riceve conferma della posizione in coda e vede risultato/classifica.
- **Host**: crea o gestisce la stanza, avvia le domande, controlla timer e valutazione, vede giocatori connessi e classifica.

Per il campeggio l'app deve funzionare senza Internet. Il requisito pratico piu importante non e la grafica sofisticata, ma l'affidabilita: connessione facile, testi leggibili al sole, pulsanti grandi, feedback immediato, nessun flusso fragile.

## 3. Scenario Operativo in Campeggio

Setup consigliato:

1. Un router Wi-Fi portatile crea la rete locale, per esempio `QuizCamp`.
2. Un laptop o mini-PC collegato alla rete avvia backend, Redis e, se serve, PostgreSQL.
3. L'host comunica ai giocatori il codice stanza e l'IP del server, oppure mostra un QR code.
4. Ogni giocatore apre l'app, sceglie "Giocatore", inserisce nome e stanza, poi partecipa.
5. L'host usa la stessa app in modalita "Host" oppure una vista su tablet/PC.

Vincoli reali da considerare:

- I telefoni possono perdere Wi-Fi o andare in standby.
- All'aperto serve contrasto alto e font leggibili.
- La rete puo non avere Internet, quindi niente login cloud, analytics o dipendenze runtime esterne.
- I giocatori devono entrare in partita in meno di un minuto.
- Il server deve avere IP visibile e stabile, meglio se statico o prenotato dal router.

## 4. Gameplay Proposto

Formato base:

1. L'host seleziona un set di domande.
2. I giocatori entrano nella lobby con nome.
3. L'host avvia una domanda.
4. Sui telefoni compaiono 4 pulsanti grandi: A, B, C, D.
5. Ogni giocatore puo rispondere una sola volta.
6. Il server conferma la posizione in coda.
7. A tempo scaduto, o quando decide l'host, parte la valutazione.
8. Se il primo ha sbagliato, l'app mostra l'errore e passa al successivo.
9. Il primo giocatore in coda con risposta corretta prende il punto.
10. Si aggiorna la classifica e si passa alla domanda successiva.

Varianti future:

- Domande a tempo con punti decrescenti.
- Domande "buzzer puro": prima prenoti il turno, poi rispondi a voce.
- Squadre invece di singoli.
- Bonus, malus, jolly e round finali.

## 5. MVP Giocabile

L'MVP deve essere piccolo ma completo:

- Schermata di connessione a server e stanza.
- Lobby con elenco giocatori.
- Modalita giocatore con pulsanti risposta.
- Modalita host con avvio domanda e trigger valutazione.
- Timer visibile.
- Ricevuta risposta con posizione in coda.
- Risultato round.
- Classifica locale della stanza.
- Gestione errori principali: server non raggiungibile, domanda non attiva, risposta gia inviata, disconnessione.

Non serve nel primo MVP:

- Account utente.
- Storico cloud.
- Marketplace domande.
- Animazioni complesse.
- Sincronizzazione Internet.

## 6. Schermate Flutter

### 6.1 Avvio e Connessione

Campi:

- IP server, con default modificabile, per esempio `192.168.1.10`.
- Porta, default `8080`.
- Codice stanza, per esempio `ROOM_404`.
- Nome giocatore.
- Scelta ruolo: Giocatore o Host.

Azioni:

- Connetti.
- Scansiona QR, fase 2.
- Ricerca server in LAN, fase 2/3.

### 6.2 Lobby

Per giocatore:

- Stato connessione.
- Nome stanza.
- Lista o numero partecipanti.
- Messaggio "In attesa dell'host".

Per host:

- Lista giocatori con stato online/offline.
- Pulsante avvia partita.
- Pulsante rimuovi giocatore, opzionale.
- Indicatore backend raggiungibile.

### 6.3 Domanda Attiva

Per giocatore:

- Titolo domanda o solo numero domanda, in base al tipo di quiz.
- Timer grande.
- Pulsanti A/B/C/D grandi, stabili, facili da premere.
- Dopo risposta: blocco input, posizione in coda, feedback "Risposta inviata".

Per host:

- Testo domanda.
- Opzioni e risposta corretta visibile solo all'host.
- Timer.
- Numero risposte ricevute.
- Pulsante chiudi e valuta.

### 6.4 Valutazione a Cascata

Tutti vedono:

- Chi viene valutato.
- Esito corretto/errato.
- Prossimo in coda, se presente.
- Vincitore del round.
- Risposta corretta.

### 6.5 Classifica

Contenuti:

- Posizione.
- Nome giocatore.
- Punti.
- Ultimo risultato.

La classifica deve essere leggibile su telefono tenuto in mano, quindi righe grandi e pochi dettagli.

## 7. Protocollo WebSocket Attuale

Endpoint:

```text
ws://<IP_SERVER>:8080/quiz-ws
```

Messaggi client verso server gia previsti:

```json
{
  "type": "JOIN_ROOM",
  "quizId": "ROOM_404",
  "userId": "player_luca_99",
  "role": "PLAYER",
  "username": "Luca"
}
```

```json
{
  "type": "SUBMIT_ANSWER",
  "quizId": "ROOM_404",
  "userId": "player_luca_99",
  "questionId": "Q_12",
  "answerId": "B",
  "clientTimestamp": 1780000000110
}
```

```json
{
  "type": "START_QUESTION",
  "quizId": "ROOM_404",
  "questionId": "Q_12"
}
```

```json
{
  "type": "TRIGGER_EVALUATION",
  "quizId": "ROOM_404",
  "questionId": "Q_12"
}
```

Messaggi server verso client gia presenti nel codice:

- `JOIN_ACK`
- `ANSWER_RECEIPT`
- `START_QUESTION`
- `EVALUATION_TRIGGERED`
- `CASCADE_EVALUATION`
- `ROUND_ENDED`
- `ERROR`

## 8. Gap da Chiudere nel Backend

Il backend e una buona base, ma oggi e piu un motore tecnico che un prodotto completo. Prima dell'app finale servono questi adeguamenti:

1. **Domande e opzioni**
   - Il codice attuale invia `START_QUESTION` con `questionId` e `durationSeconds`, ma non manda testo domanda e opzioni.
   - La documentazione invece prevede anche `options`.
   - Decisione consigliata: il backend deve inviare domanda completa oppure l'app deve avere un catalogo locale sincronizzato per `questionId`.

2. **Risposta corretta**
   - Nel codice la risposta corretta e hardcoded a `"C"`.
   - Serve leggerla da database, file quiz o payload host.

3. **Classifica**
   - La documentazione parla di punti, ma il codice non conserva ancora punteggi reali.
   - Serve evento `SCOREBOARD_UPDATED` o includere classifica in `ROUND_ENDED`.

4. **Username**
   - `JOIN_ROOM` riceve `username`, ma diversi eventi usano solo `userId`.
   - Per una UI gradevole servono nomi leggibili negli eventi.

5. **Lobby**
   - Manca un broadcast tipo `PLAYER_JOINED`, `PLAYER_LEFT`, `LOBBY_STATE`.
   - L'host deve vedere chi e dentro prima di partire.

6. **Ruoli**
   - Il ruolo viene salvato, ma molte operazioni non verificano ancora che solo l'host possa avviare domanda o valutazione.
   - Serve autorizzazione minima lato server.

7. **Riconnessione**
   - Se un telefono perde Wi-Fi, deve poter rientrare con stesso `userId`.
   - Serve regola chiara: mantiene punteggio? puo rispondere se la domanda e gia attiva?

8. **Heartbeat**
   - Serve ping/pong applicativo o controllo periodico per mostrare stato online/offline.

## 9. Architettura Flutter Consigliata

Seguendo una struttura a livelli:

```text
lib/
  app/
    app.dart
    router.dart
    theme.dart
  features/
    connection/
      data/
      ui/
      view_model/
    lobby/
      data/
      ui/
      view_model/
    game/
      data/
      domain/
      ui/
      view_model/
    scoreboard/
      domain/
      ui/
      view_model/
  shared/
    models/
    services/
    widgets/
```

### Data Layer

Responsabilita:

- Aprire e mantenere il WebSocket.
- Serializzare/deserializzare eventi JSON.
- Gestire riconnessione e stream di eventi.
- Caricare quiz locali, se scelti per MVP.

Classi suggerite:

- `QuizWebSocketService`
- `QuizEventCodec`
- `QuizRepository`
- `LocalQuizCatalogService`
- `ConnectionRepository`

### Logic/ViewModel Layer

Responsabilita:

- Trasformare eventi WebSocket in stato UI.
- Bloccare i pulsanti dopo la risposta.
- Gestire timer lato client solo per visualizzazione.
- Coordinare flussi host e player.

ViewModel suggeriti:

- `ConnectionViewModel`
- `LobbyViewModel`
- `PlayerGameViewModel`
- `HostGameViewModel`
- `ScoreboardViewModel`

### UI Layer

Responsabilita:

- Widget semplici e reattivi.
- Nessuna logica WebSocket dentro i widget.
- Pulsanti grandi e stati chiari.

Widget utili:

- `AnswerButton`
- `ConnectionStatusPill`
- `CountdownRing`
- `PlayerList`
- `ScoreboardList`
- `RoundResultPanel`

## 10. Modelli di Dominio

Modelli minimi:

```text
QuizRoom
- id
- hostId
- players
- state

Player
- id
- username
- role
- isOnline
- score

Question
- id
- text
- options
- correctAnswerId
- durationSeconds

AnswerOption
- id
- text

RoundState
- question
- phase: waiting, active, answered, evaluating, ended
- selectedAnswerId
- queuePosition
- winner
- correctAnswerId

QuizEvent
- type
- payload
```

## 11. Stati UI del Giocatore

Stati consigliati:

- `disconnected`: non collegato al server.
- `connecting`: tentativo in corso.
- `joinedLobby`: entrato in stanza.
- `waitingForQuestion`: pronto, in attesa.
- `questionActive`: pulsanti abilitati.
- `answerSubmitted`: pulsanti bloccati, mostra posizione.
- `evaluating`: mostra cascata.
- `roundEnded`: mostra vincitore e risposta corretta.
- `connectionLost`: overlay di riconnessione.

## 12. UX per Smartphone

Scelte pratiche:

- Pulsanti risposta a tutta larghezza o griglia 2x2.
- Altezza minima pulsante: 96 px.
- Colori molto distinguibili, non solo variazioni della stessa tinta.
- Feedback immediato al tap: animazione breve, vibrazione leggera, blocco input.
- Testi essenziali, niente istruzioni lunghe durante la partita.
- Modalita sempre attiva: prevenire sleep durante round, se possibile.
- Layout portrait come default; landscape opzionale per host/tablet.

Colori suggeriti:

- A: blu.
- B: verde.
- C: giallo/arancio.
- D: rosso.
- Stato neutro: grigio scuro su sfondo chiaro oppure tema scuro ad alto contrasto.

## 13. Roadmap Tecnica

### Fase 1 - Prototipo Flutter collegato al backend

- Creare progetto Flutter.
- Implementare connessione WebSocket.
- Implementare join stanza.
- Implementare schermata player con invio risposta.
- Implementare schermata host minima con start question e trigger evaluation.
- Gestire eventi base gia disponibili.

### Fase 2 - Rendere il gioco completo

- Aggiungere catalogo domande.
- Rimuovere risposta corretta hardcoded dal backend.
- Aggiungere classifica.
- Aggiungere lobby completa.
- Aggiungere username negli eventi.
- Aggiungere controlli ruolo host.

### Fase 3 - Preparazione campeggio

- QR code per connessione rapida.
- Riconnessione robusta.
- Wake lock durante partita.
- Test con 10-30 telefoni sulla stessa rete.
- Script di avvio server semplificato.
- Pacchetto offline: backend, Redis, istruzioni e app installabile.

## 14. Pacchetto "Pronto per il Campeggio"

Per arrivare a una serata davvero usabile serve preparare:

- App Flutter installata sugli smartphone, almeno Android in APK.
- Backend avviabile con un comando.
- Redis avviabile via Docker/Podman o binario locale.
- Quiz di prova gia caricato.
- Router Wi-Fi dedicato.
- Foglio rapido per l'host con IP, stanza e procedura.
- Test generale prima di partire, non direttamente al tavolo.

## 15. Decisioni da Prendere

Prima di scrivere il client definitivo conviene decidere:

1. L'host usera smartphone, tablet o PC?
2. Le domande vivranno nel backend, in un file locale dell'app o in entrambi?
3. Il gioco e individuale o a squadre?
4. Si risponde scegliendo A/B/C/D sul telefono o il telefono serve solo da buzzer?
5. Serve supporto iPhone oltre ad Android?
6. Quanti telefoni realistici userete in campeggio?

Scelta consigliata per partire: una sola app Flutter con modalita Host/Giocatore, domande in JSON locale o backend, Android come primo target, gioco individuale con risposte A/B/C/D.

