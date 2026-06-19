enum PlayerRole {
  player,
  host;

  String get wireValue => switch (this) {
    PlayerRole.player => 'PLAYER',
    PlayerRole.host => 'HOST',
  };

  String get label => switch (this) {
    PlayerRole.player => 'Giocatore',
    PlayerRole.host => 'Host',
  };

  static PlayerRole fromWire(String? value) {
    return value == 'HOST' ? PlayerRole.host : PlayerRole.player;
  }
}

enum ConnectionStatus {
  disconnected,
  connecting,
  connected,
  error;

  String get label => switch (this) {
    ConnectionStatus.disconnected => 'Offline',
    ConnectionStatus.connecting => 'Connessione',
    ConnectionStatus.connected => 'Connesso',
    ConnectionStatus.error => 'Errore',
  };
}

enum RoundPhase {
  setup,
  lobby,
  waitingForQuestion,
  questionActive,
  answerSubmitted,
  evaluating,
  roundEnded,
  connectionLost,
}

class ConnectionSettings {
  const ConnectionSettings({
    required this.serverHost,
    required this.port,
    required this.quizId,
    required this.username,
    required this.role,
  });

  final String serverHost;
  final int port;
  final String quizId;
  final String username;
  final PlayerRole role;

  Uri get webSocketUri {
    final trimmed = serverHost.trim();
    if (trimmed.startsWith('ws://') || trimmed.startsWith('wss://')) {
      final parsed = Uri.parse(trimmed);
      return parsed.hasPort ? parsed : parsed.replace(port: port);
    }

    return Uri(scheme: 'ws', host: trimmed, port: port, path: '/quiz-ws');
  }

  ConnectionSettings copyWith({
    String? serverHost,
    int? port,
    String? quizId,
    String? username,
    PlayerRole? role,
  }) {
    return ConnectionSettings(
      serverHost: serverHost ?? this.serverHost,
      port: port ?? this.port,
      quizId: quizId ?? this.quizId,
      username: username ?? this.username,
      role: role ?? this.role,
    );
  }
}

class Player {
  const Player({
    required this.id,
    required this.username,
    required this.role,
    required this.isOnline,
    required this.score,
  });

  final String id;
  final String username;
  final PlayerRole role;
  final bool isOnline;
  final int score;

  Player copyWith({
    String? id,
    String? username,
    PlayerRole? role,
    bool? isOnline,
    int? score,
  }) {
    return Player(
      id: id ?? this.id,
      username: username ?? this.username,
      role: role ?? this.role,
      isOnline: isOnline ?? this.isOnline,
      score: score ?? this.score,
    );
  }
}

class AnswerOption {
  const AnswerOption({required this.id, required this.text});

  final String id;
  final String text;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswerId,
    required this.durationSeconds,
  });

  final String id;
  final String text;
  final List<AnswerOption> options;
  final String correctAnswerId;
  final int durationSeconds;

  QuizQuestion copyWith({
    String? id,
    String? text,
    List<AnswerOption>? options,
    String? correctAnswerId,
    int? durationSeconds,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      text: text ?? this.text,
      options: options ?? this.options,
      correctAnswerId: correctAnswerId ?? this.correctAnswerId,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  static QuizQuestion fallback(String id, int durationSeconds) {
    return QuizQuestion(
      id: id,
      text: 'Domanda $id',
      correctAnswerId: 'C',
      durationSeconds: durationSeconds,
      options: const [
        AnswerOption(id: 'A', text: 'Opzione A'),
        AnswerOption(id: 'B', text: 'Opzione B'),
        AnswerOption(id: 'C', text: 'Opzione C'),
        AnswerOption(id: 'D', text: 'Opzione D'),
      ],
    );
  }
}

class CascadeEvaluation {
  const CascadeEvaluation({
    required this.evaluatedUserId,
    required this.isCorrect,
    this.username,
    this.nextInQueue,
  });

  final String evaluatedUserId;
  final String? username;
  final bool isCorrect;
  final String? nextInQueue;
}

class RoundResult {
  const RoundResult({
    required this.questionId,
    required this.winnerUserId,
    required this.correctAnswerId,
    required this.pointsAwarded,
    this.winnerUsername,
  });

  final String questionId;
  final String winnerUserId;
  final String? winnerUsername;
  final String correctAnswerId;
  final int pointsAwarded;

  bool get hasWinner => winnerUserId != 'NONE';
}
