import '../../../shared/services/quiz_web_socket_service.dart';
import '../domain/quiz_models.dart';
import 'quiz_event.dart';

class QuizRepository {
  QuizRepository({required this.socket});

  final QuizSocketClient socket;

  Stream<QuizEvent> get events => socket.events;

  Future<void> connect(ConnectionSettings settings) {
    return socket.connect(settings.webSocketUri);
  }

  void joinRoom({
    required ConnectionSettings settings,
    required String userId,
  }) {
    socket.send({
      'type': 'JOIN_ROOM',
      'quizId': settings.quizId,
      'userId': userId,
      'role': settings.role.wireValue,
      'username': settings.username,
    });
  }

  void submitAnswer({
    required String quizId,
    required String userId,
    required String questionId,
    required String answerId,
  }) {
    socket.send({
      'type': 'SUBMIT_ANSWER',
      'quizId': quizId,
      'userId': userId,
      'questionId': questionId,
      'answerId': answerId,
      'clientTimestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void startQuestion({required String quizId, required String questionId}) {
    socket.send({
      'type': 'START_QUESTION',
      'quizId': quizId,
      'questionId': questionId,
    });
  }

  void triggerEvaluation({required String quizId, required String questionId}) {
    socket.send({
      'type': 'TRIGGER_EVALUATION',
      'quizId': quizId,
      'questionId': questionId,
    });
  }

  Future<void> disconnect() {
    return socket.close();
  }
}
