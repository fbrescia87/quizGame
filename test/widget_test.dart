import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_camp/app/app.dart';
import 'package:quiz_camp/features/game/data/quiz_event.dart';
import 'package:quiz_camp/features/game/data/quiz_repository.dart';
import 'package:quiz_camp/shared/services/quiz_web_socket_service.dart';

void main() {
  testWidgets('shows the LAN room connection form', (tester) async {
    final socket = _FakeSocketClient();
    final repository = QuizRepository(socket: socket);

    await tester.pumpWidget(QuizCampApp(repository: repository));

    expect(find.text('Quiz Camp'), findsOneWidget);
    expect(find.text('Stanza LAN'), findsOneWidget);
    expect(find.text('IP server'), findsOneWidget);
    expect(find.text('Connetti'), findsOneWidget);
    expect(find.text('Giocatore'), findsOneWidget);
    expect(find.text('Host'), findsOneWidget);
  });
}

class _FakeSocketClient implements QuizSocketClient {
  final _events = StreamController<QuizEvent>.broadcast();

  @override
  Stream<QuizEvent> get events => _events.stream;

  @override
  Future<void> close() async {
    await _events.close();
  }

  @override
  Future<void> connect(Uri uri) async {}

  @override
  void send(Map<String, dynamic> payload) {}
}
