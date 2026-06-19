import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/game/data/quiz_repository.dart';
import 'shared/services/quiz_web_socket_service.dart';

void main() {
  final repository = QuizRepository(socket: QuizWebSocketService());
  runApp(QuizCampApp(repository: repository));
}
