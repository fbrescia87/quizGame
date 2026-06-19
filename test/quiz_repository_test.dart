import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_camp/features/game/data/quiz_event.dart';
import 'package:quiz_camp/features/game/data/quiz_repository.dart';
import 'package:quiz_camp/features/game/domain/quiz_models.dart';
import 'package:quiz_camp/shared/services/quiz_web_socket_service.dart';

void main() {
  test('sends backend-compatible quiz commands', () async {
    final socket = _RecordingSocketClient();
    final repository = QuizRepository(socket: socket);
    const settings = ConnectionSettings(
      serverHost: '192.168.1.10',
      port: 8080,
      quizId: 'ROOM_404',
      username: 'Luca',
      role: PlayerRole.player,
    );

    await repository.connect(settings);
    repository.joinRoom(settings: settings, userId: 'player_luca');
    repository.startQuestion(quizId: 'ROOM_404', questionId: 'Q_1');
    repository.submitAnswer(
      quizId: 'ROOM_404',
      userId: 'player_luca',
      questionId: 'Q_1',
      answerId: 'C',
    );
    repository.triggerEvaluation(quizId: 'ROOM_404', questionId: 'Q_1');

    expect(socket.connectedUri, settings.webSocketUri);
    expect(socket.sent[0], {
      'type': 'JOIN_ROOM',
      'quizId': 'ROOM_404',
      'userId': 'player_luca',
      'role': 'PLAYER',
      'username': 'Luca',
    });
    expect(socket.sent[1], {
      'type': 'START_QUESTION',
      'quizId': 'ROOM_404',
      'questionId': 'Q_1',
    });
    expect(socket.sent[2]['type'], 'SUBMIT_ANSWER');
    expect(socket.sent[2]['answerId'], 'C');
    expect(socket.sent[2]['clientTimestamp'], isA<int>());
    expect(socket.sent[3], {
      'type': 'TRIGGER_EVALUATION',
      'quizId': 'ROOM_404',
      'questionId': 'Q_1',
    });
  });
}

class _RecordingSocketClient implements QuizSocketClient {
  final _events = StreamController<QuizEvent>.broadcast();
  final List<Map<String, dynamic>> sent = [];
  Uri? connectedUri;

  @override
  Stream<QuizEvent> get events => _events.stream;

  @override
  Future<void> close() async {
    await _events.close();
  }

  @override
  Future<void> connect(Uri uri) async {
    connectedUri = uri;
  }

  @override
  void send(Map<String, dynamic> payload) {
    sent.add(payload);
  }
}
