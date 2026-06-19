# Quiz Camp

App Flutter per giocare a quiz in LAN offline, pensata per smartphone usati in campeggio. L'app si collega al backend WebSocket presente nello zip originale tramite:

```text
ws://<IP_SERVER>:8080/quiz-ws
```

## MVP Incluso

- Connessione a server, porta e stanza.
- Scelta ruolo: Giocatore o Host.
- Join stanza con payload `JOIN_ROOM`.
- Pulsantiera giocatore A/B/C/D.
- Console host con avvio domanda e trigger valutazione.
- Timer locale di visualizzazione.
- Ricevuta risposta con posizione in coda.
- Valutazione a cascata e risultato round.
- Classifica locale della sessione.
- Configurazione Android per WebSocket `ws://` in LAN.

## Linea UI

La UI e impostata per smartphone Android/iOS con uso in LAN:

- contrasto alto e palette a stati distinti;
- pulsanti risposta grandi e facili da premere;
- gerarchia chiara tra stanza, stato, domanda e azione primaria;
- testo breve e diretto;
- layout responsive per telefono e desktop/web preview;
- indicatori visivi non basati solo sul colore, con icone e testo.

## Avvio Flutter

```bash
flutter pub get
flutter run -d chrome
```

Per Android:

```bash
flutter run -d android
```

Per generare un APK:

```bash
flutter build apk
```

APK release generato in:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Per iOS simulator:

```bash
flutter build ios --simulator
```

Per iPhone fisico, prima verifica la build senza firma:

```bash
flutter build ios --release --no-codesign
```

Poi apri `ios/Runner.xcworkspace` in Xcode, seleziona Team e Bundle Identifier, collega un iPhone con Developer Mode attivo e installa da Xcode.

## Backend Atteso

Il backend deve essere avviato sulla macchina host nella stessa rete Wi-Fi:

```text
ws://<IP_DEL_SERVER>:8080/quiz-ws
```

Nel form dell'app inserisci:

- IP server: per esempio `192.168.1.10`
- Porta: `8080`
- Stanza: `ROOM_404`
- Nome: nome visibile del giocatore

## Note Attuali

Il backend dello zip valuta ancora la risposta corretta come `C` hardcoded. Per questo il catalogo locale iniziale usa domande con risposta corretta `C`, in modo che il prototipo sia coerente.

Android e iOS sono configurati per collegarsi a un backend locale in LAN tramite `ws://`. Su iOS comparira la richiesta di accesso alla rete locale: va accettata per raggiungere il server del quiz.

Da completare lato backend per una partita completa:

- invio di testo domanda e opzioni dal server;
- risposta corretta letta da catalogo/database;
- classifica server-side;
- eventi lobby `PLAYER_JOINED`, `PLAYER_LEFT`, `LOBBY_STATE`;
- autorizzazione dei comandi riservati all'host;
- riconnessione robusta.

## Verifica

```bash
flutter analyze
flutter test
```
