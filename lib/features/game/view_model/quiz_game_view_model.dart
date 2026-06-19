import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/local_quiz_catalog.dart';
import '../data/quiz_event.dart';
import '../data/quiz_repository.dart';
import '../domain/quiz_models.dart';

class QuizGameViewModel extends ChangeNotifier {
  QuizGameViewModel({required this.repository}) {
    _eventSubscription = repository.events.listen(_handleEvent);
  }

  final QuizRepository repository;
  final LocalQuizCatalog _catalog = LocalQuizCatalog();
  late final StreamSubscription<QuizEvent> _eventSubscription;

  ConnectionSettings? settings;
  ConnectionStatus connectionStatus = ConnectionStatus.disconnected;
  RoundPhase phase = RoundPhase.setup;
  QuizQuestion? currentQuestion;
  CascadeEvaluation? lastCascade;
  RoundResult? roundResult;
  String? selectedAnswerId;
  String? errorMessage;
  String statusMessage = 'Configura la stanza';
  int? queuePosition;
  int? secondsRemaining;

  final List<Player> _players = [];
  int _questionIndex = 0;
  Timer? _timer;
  String? _userId;

  String get userId => _userId ??= _buildUserId('player');

  List<Player> get players {
    final sorted = [..._players]
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        return byScore == 0 ? a.username.compareTo(b.username) : byScore;
      });
    return List.unmodifiable(sorted);
  }

  bool get isConnected => connectionStatus == ConnectionStatus.connected;

  bool get isHost => settings?.role == PlayerRole.host;

  bool get canSubmitAnswer {
    return isConnected &&
        !isHost &&
        phase == RoundPhase.questionActive &&
        selectedAnswerId == null &&
        currentQuestion != null;
  }

  bool get canStartQuestion {
    return isConnected &&
        isHost &&
        phase != RoundPhase.questionActive &&
        phase != RoundPhase.answerSubmitted &&
        phase != RoundPhase.evaluating;
  }

  bool get canTriggerEvaluation {
    return isConnected &&
        isHost &&
        currentQuestion != null &&
        (phase == RoundPhase.questionActive ||
            phase == RoundPhase.answerSubmitted);
  }

  String get playerName {
    return settings?.username.trim().isNotEmpty == true
        ? settings!.username.trim()
        : 'Giocatore';
  }

  Future<void> connect(ConnectionSettings nextSettings) async {
    errorMessage = null;
    statusMessage = 'Connessione al server';
    connectionStatus = ConnectionStatus.connecting;
    phase = RoundPhase.setup;
    notifyListeners();

    try {
      final normalized = nextSettings.copyWith(
        serverHost: nextSettings.serverHost.trim(),
        quizId: nextSettings.quizId.trim().isEmpty
            ? 'ROOM_404'
            : nextSettings.quizId.trim(),
        username: nextSettings.username.trim().isEmpty
            ? 'Giocatore'
            : nextSettings.username.trim(),
      );

      if (normalized.serverHost.isEmpty) {
        throw const FormatException('Inserisci IP server');
      }

      _userId = _buildUserId(normalized.username);
      await repository.connect(normalized);
      settings = normalized;
      connectionStatus = ConnectionStatus.connected;
      phase = RoundPhase.lobby;
      statusMessage = 'Stanza ${normalized.quizId}';
      _addOrUpdatePlayer(
        Player(
          id: userId,
          username: normalized.username,
          role: normalized.role,
          isOnline: true,
          score: 0,
        ),
      );
      repository.joinRoom(settings: normalized, userId: userId);
    } catch (error) {
      connectionStatus = ConnectionStatus.error;
      phase = RoundPhase.setup;
      errorMessage = _friendlyError(error);
      statusMessage = 'Connessione non riuscita';
    }

    notifyListeners();
  }

  Future<void> disconnect() async {
    _stopTimer();
    await repository.disconnect();
    settings = null;
    connectionStatus = ConnectionStatus.disconnected;
    phase = RoundPhase.setup;
    currentQuestion = null;
    lastCascade = null;
    roundResult = null;
    selectedAnswerId = null;
    queuePosition = null;
    secondsRemaining = null;
    statusMessage = 'Configura la stanza';
    errorMessage = null;
    _players.clear();
    notifyListeners();
  }

  void startNextQuestion() {
    final activeSettings = settings;
    if (activeSettings == null || !canStartQuestion) {
      return;
    }

    final question = _catalog.byIndex(_questionIndex++);
    _activateQuestion(question);
    try {
      repository.startQuestion(
        quizId: activeSettings.quizId,
        questionId: question.id,
      );
    } catch (error) {
      _setError(_friendlyError(error));
    }
  }

  void submitAnswer(String answerId) {
    final activeSettings = settings;
    final question = currentQuestion;
    if (activeSettings == null || question == null || !canSubmitAnswer) {
      return;
    }

    selectedAnswerId = answerId;
    queuePosition = null;
    phase = RoundPhase.answerSubmitted;
    statusMessage = 'Risposta inviata';
    notifyListeners();

    try {
      repository.submitAnswer(
        quizId: activeSettings.quizId,
        userId: userId,
        questionId: question.id,
        answerId: answerId,
      );
    } catch (error) {
      selectedAnswerId = null;
      phase = RoundPhase.questionActive;
      _setError(_friendlyError(error));
    }
  }

  void triggerEvaluation() {
    final activeSettings = settings;
    final question = currentQuestion;
    if (activeSettings == null || question == null || !canTriggerEvaluation) {
      return;
    }

    phase = RoundPhase.evaluating;
    statusMessage = 'Valutazione in corso';
    notifyListeners();

    try {
      repository.triggerEvaluation(
        quizId: activeSettings.quizId,
        questionId: question.id,
      );
    } catch (error) {
      _setError(_friendlyError(error));
    }
  }

  void _handleEvent(QuizEvent event) {
    switch (event.type) {
      case 'JOIN_ACK':
        errorMessage = null;
        statusMessage = 'Dentro la stanza';
        phase = RoundPhase.lobby;
      case 'START_QUESTION':
        final questionId = event.stringValue('questionId') ?? 'Q_1';
        final duration = event.intValue('durationSeconds') ?? 15;
        _activateQuestion(_catalog.byId(questionId, durationSeconds: duration));
      case 'ANSWER_RECEIPT':
        queuePosition = event.intValue('queuePosition');
        phase = RoundPhase.answerSubmitted;
        statusMessage = queuePosition == null
            ? 'Risposta registrata'
            : 'Posizione in coda: $queuePosition';
      case 'EVALUATION_TRIGGERED':
        phase = RoundPhase.evaluating;
        statusMessage = 'Valutazione in corso';
      case 'CASCADE_EVALUATION':
        lastCascade = CascadeEvaluation(
          evaluatedUserId: event.stringValue('evaluatedUserId') ?? '',
          username: event.stringValue('username'),
          isCorrect: event.boolValue('isCorrect') ?? false,
          nextInQueue: event.stringValue('nextInQueue'),
        );
        phase = RoundPhase.evaluating;
        statusMessage = _cascadeStatus(lastCascade!);
      case 'ROUND_ENDED':
        _handleRoundEnded(event);
      case 'ERROR':
        _handleBackendError(event.stringValue('reason') ?? 'Errore backend');
      case 'PLAYER_JOINED':
        _handlePlayerJoined(event);
      case 'PLAYER_LEFT':
        _markPlayerOffline(event.stringValue('userId'));
      case 'LOCAL_CONNECTION_CLOSED':
        _handleConnectionLost('Connessione chiusa');
      case 'LOCAL_CONNECTION_ERROR':
        _handleConnectionLost(event.stringValue('reason') ?? 'Errore rete');
      case 'LOCAL_PARSE_ERROR':
        _setError(event.stringValue('reason') ?? 'Evento non leggibile');
    }

    notifyListeners();
  }

  void _activateQuestion(QuizQuestion question) {
    currentQuestion = question;
    roundResult = null;
    lastCascade = null;
    selectedAnswerId = null;
    queuePosition = null;
    phase = RoundPhase.questionActive;
    statusMessage = 'Domanda attiva';
    secondsRemaining = question.durationSeconds;
    _startTimer(question.durationSeconds);
  }

  void _handleRoundEnded(QuizEvent event) {
    _stopTimer();
    final winnerUserId = event.stringValue('winnerUserId') ?? 'NONE';
    final winnerUsername = event.stringValue('winnerUsername');
    final points = event.intValue('pointsAwarded') ?? 1;

    roundResult = RoundResult(
      questionId: event.stringValue('questionId') ?? currentQuestion?.id ?? '',
      winnerUserId: winnerUserId,
      winnerUsername: winnerUsername,
      correctAnswerId:
          event.stringValue('correctAnswerId') ??
          currentQuestion?.correctAnswerId ??
          'C',
      pointsAwarded: points,
    );

    if (roundResult!.hasWinner) {
      _incrementScore(winnerUserId, winnerUsername, points);
      statusMessage = 'Punto assegnato';
    } else {
      statusMessage = 'Nessun vincitore';
    }

    phase = RoundPhase.roundEnded;
  }

  void _handleBackendError(String reason) {
    final message = switch (reason) {
      'QUESTION_NOT_ACTIVE' => 'Domanda non attiva',
      'ALREADY_SUBMITTED' => 'Risposta gia inviata',
      _ => reason,
    };
    _setError(message);
  }

  void _handleConnectionLost(String reason) {
    if (connectionStatus == ConnectionStatus.disconnected) {
      return;
    }

    _stopTimer();
    connectionStatus = ConnectionStatus.error;
    phase = RoundPhase.connectionLost;
    errorMessage = reason;
    statusMessage = 'Connessione persa';
  }

  void _handlePlayerJoined(QuizEvent event) {
    final playerId = event.stringValue('userId');
    if (playerId == null) {
      return;
    }
    _addOrUpdatePlayer(
      Player(
        id: playerId,
        username: event.stringValue('username') ?? playerId,
        role: PlayerRole.fromWire(event.stringValue('role')),
        isOnline: true,
        score: event.intValue('score') ?? 0,
      ),
    );
  }

  void _addOrUpdatePlayer(Player player) {
    final index = _players.indexWhere((item) => item.id == player.id);
    if (index == -1) {
      _players.add(player);
      return;
    }

    _players[index] = _players[index].copyWith(
      username: player.username,
      role: player.role,
      isOnline: player.isOnline,
      score: player.score,
    );
  }

  void _markPlayerOffline(String? playerId) {
    if (playerId == null) {
      return;
    }
    final index = _players.indexWhere((item) => item.id == playerId);
    if (index != -1) {
      _players[index] = _players[index].copyWith(isOnline: false);
    }
  }

  void _incrementScore(String playerId, String? username, int points) {
    final index = _players.indexWhere((item) => item.id == playerId);
    if (index == -1) {
      _players.add(
        Player(
          id: playerId,
          username: username ?? playerId,
          role: PlayerRole.player,
          isOnline: true,
          score: points,
        ),
      );
      return;
    }

    _players[index] = _players[index].copyWith(
      username: username ?? _players[index].username,
      score: _players[index].score + points,
    );
  }

  void _startTimer(int seconds) {
    _stopTimer();
    secondsRemaining = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = secondsRemaining ?? 0;
      if (current <= 0) {
        _stopTimer();
      } else {
        secondsRemaining = current - 1;
      }
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _setError(String message) {
    errorMessage = message;
    statusMessage = message;
  }

  String _cascadeStatus(CascadeEvaluation cascade) {
    final name = cascade.username ?? cascade.evaluatedUserId;
    if (cascade.isCorrect) {
      return '$name corretto';
    }
    return '$name ha sbagliato';
  }

  String _friendlyError(Object error) {
    final raw = error.toString();
    return raw
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '');
  }

  String _buildUserId(String seed) {
    final normalized = seed
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final safeSeed = normalized.isEmpty ? 'player' : normalized;
    return '${safeSeed}_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  void dispose() {
    _stopTimer();
    _eventSubscription.cancel();
    repository.disconnect();
    super.dispose();
  }
}
