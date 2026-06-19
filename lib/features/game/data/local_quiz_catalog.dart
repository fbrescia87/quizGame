import '../domain/quiz_models.dart';

class LocalQuizCatalog {
  static const questions = [
    QuizQuestion(
      id: 'Q_1',
      text: 'In campeggio, quale risorsa conviene tenere sempre a portata?',
      correctAnswerId: 'C',
      durationSeconds: 15,
      options: [
        AnswerOption(id: 'A', text: 'Un cavo HDMI'),
        AnswerOption(id: 'B', text: 'Una playlist offline'),
        AnswerOption(id: 'C', text: 'Acqua potabile'),
        AnswerOption(id: 'D', text: 'Una coperta elegante'),
      ],
    ),
    QuizQuestion(
      id: 'Q_2',
      text: 'Quale scelta aiuta di piu una serata quiz senza Internet?',
      correctAnswerId: 'C',
      durationSeconds: 15,
      options: [
        AnswerOption(id: 'A', text: 'Streaming video'),
        AnswerOption(id: 'B', text: 'Login social'),
        AnswerOption(id: 'C', text: 'Rete Wi-Fi locale'),
        AnswerOption(id: 'D', text: 'Notifiche cloud'),
      ],
    ),
    QuizQuestion(
      id: 'Q_3',
      text: 'Nel gioco, chi prende il punto secondo il motore attuale?',
      correctAnswerId: 'C',
      durationSeconds: 15,
      options: [
        AnswerOption(id: 'A', text: 'Chi urla piu forte'),
        AnswerOption(id: 'B', text: 'L ultimo che risponde'),
        AnswerOption(id: 'C', text: 'Il primo corretto in coda'),
        AnswerOption(id: 'D', text: 'Chi ha piu batteria'),
      ],
    ),
    QuizQuestion(
      id: 'Q_4',
      text:
          'Perche il server usa il proprio timestamp per ordinare le risposte?',
      correctAnswerId: 'C',
      durationSeconds: 15,
      options: [
        AnswerOption(id: 'A', text: 'Per colorare i pulsanti'),
        AnswerOption(id: 'B', text: 'Per salvare memoria'),
        AnswerOption(id: 'C', text: 'Per evitare clock diversi'),
        AnswerOption(id: 'D', text: 'Per spegnere il timer'),
      ],
    ),
    QuizQuestion(
      id: 'Q_5',
      text: 'Quale feedback serve subito dopo il tap su una risposta?',
      correctAnswerId: 'C',
      durationSeconds: 15,
      options: [
        AnswerOption(id: 'A', text: 'Una pagina nuova'),
        AnswerOption(id: 'B', text: 'Silenzio totale'),
        AnswerOption(id: 'C', text: 'Conferma e posizione'),
        AnswerOption(id: 'D', text: 'Un campo password'),
      ],
    ),
  ];

  QuizQuestion byId(String questionId, {int? durationSeconds}) {
    final match = questions.where((question) => question.id == questionId);
    if (match.isEmpty) {
      return QuizQuestion.fallback(questionId, durationSeconds ?? 15);
    }

    final question = match.first;
    return durationSeconds == null
        ? question
        : question.copyWith(durationSeconds: durationSeconds);
  }

  QuizQuestion byIndex(int index) {
    return questions[index % questions.length];
  }
}
