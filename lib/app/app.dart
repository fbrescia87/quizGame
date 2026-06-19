import 'package:flutter/material.dart';

import '../features/game/data/quiz_repository.dart';
import '../features/game/ui/quiz_home_screen.dart';
import '../features/game/view_model/quiz_game_view_model.dart';
import 'theme.dart';

class QuizCampApp extends StatefulWidget {
  const QuizCampApp({required this.repository, super.key});

  final QuizRepository repository;

  @override
  State<QuizCampApp> createState() => _QuizCampAppState();
}

class _QuizCampAppState extends State<QuizCampApp> {
  late final QuizGameViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = QuizGameViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quiz Camp',
      theme: buildQuizCampTheme(),
      home: QuizHomeScreen(viewModel: _viewModel),
    );
  }
}
