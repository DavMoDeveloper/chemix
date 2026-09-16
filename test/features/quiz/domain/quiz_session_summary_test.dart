import 'package:chemix/features/progress/data/progress_repository.dart';
import 'package:chemix/features/quiz/domain/question.dart';
import 'package:chemix/features/quiz/domain/quiz_session_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('separa temas reforzados y pendientes', () {
    final summary = QuizSessionSummary.fromAnswers([
      QuizAnswerRecord(question: _symbolQuestion, selectedIndex: 0),
      QuizAnswerRecord(question: _categoryQuestion, selectedIndex: 0),
    ]);

    expect(summary.reinforcedTopics, ['Símbolo a nombre']);
    expect(summary.pendingTopics, ['Categorías de elementos']);
  });

  test('un error prevalece sobre un acierto del mismo tema', () {
    final summary = QuizSessionSummary.fromAnswers([
      QuizAnswerRecord(question: _symbolQuestion, selectedIndex: 0),
      QuizAnswerRecord(question: _otherSymbolQuestion, selectedIndex: 0),
    ]);

    expect(summary.reinforcedTopics, isEmpty);
    expect(summary.pendingTopics, ['Símbolo a nombre']);
  });

  test('elimina temas repetidos del resumen', () {
    final summary = QuizSessionSummary.fromAnswers([
      QuizAnswerRecord(question: _symbolQuestion, selectedIndex: 0),
      QuizAnswerRecord(question: _symbolQuestion, selectedIndex: 0),
    ]);

    expect(summary.reinforcedTopics, ['Símbolo a nombre']);
    expect(summary.pendingTopics, isEmpty);
  });
}

const _symbolQuestion = Question(
  itemId: 'H',
  itemType: 'element',
  questionType: 'symbol_to_name',
  prompt: '¿Qué elemento representa H?',
  options: ['Hidrógeno', 'Helio', 'Hierro', 'Hafnio'],
  correctIndex: 0,
  explanation: 'H representa al hidrógeno.',
);

const _otherSymbolQuestion = Question(
  itemId: 'He',
  itemType: 'element',
  questionType: 'symbol_to_name',
  prompt: '¿Qué elemento representa He?',
  options: ['Hidrógeno', 'Helio', 'Hierro', 'Hafnio'],
  correctIndex: 1,
  explanation: 'He representa al helio.',
);

const _categoryQuestion = Question(
  itemId: 'Na',
  itemType: 'element',
  questionType: 'category',
  prompt: '¿A qué categoría pertenece el sodio?',
  options: ['Halógeno', 'Metal alcalino', 'Gas noble', 'Metaloide'],
  correctIndex: 1,
  explanation: 'El sodio es un metal alcalino.',
);
