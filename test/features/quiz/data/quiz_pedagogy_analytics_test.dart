import 'package:chemix/features/quiz/data/quiz_pedagogy_analytics.dart';
import 'package:chemix/features/quiz/domain/question.dart';
import 'package:chemix/features/quiz/domain/quiz_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('registra los atributos pedagógicos de una respuesta', () async {
    String? eventName;
    Map<String, Object>? eventParams;
    final analytics = QuizPedagogyAnalytics.withLogger((
      name, {
      params,
    }) async {
      eventName = name;
      eventParams = params;
    });

    await analytics.logAnswer(
      question: _question,
      mode: QuizMode.compounds,
      isCorrect: false,
    );

    expect(eventName, 'quiz_answer');
    expect(eventParams, {
      'question_id': 'compound:water:formula_to_name',
      'item_type': 'compound',
      'question_type': 'formula_to_name',
      'difficulty': 'basic',
      'source': 'generated',
      'quiz_mode': 'compounds',
      'is_correct': 0,
    });
  });

  test('un fallo de analítica no interrumpe el flujo', () async {
    final analytics = QuizPedagogyAnalytics.withLogger((
      name, {
      params,
    }) async {
      throw StateError('Analítica no disponible');
    });

    await expectLater(
      analytics.logAnswer(
        question: _question,
        mode: QuizMode.mixed,
        isCorrect: true,
      ),
      completes,
    );
  });

  test('registra inicio y final con distribución y duración', () async {
    final events = <String, Map<String, Object>?>{};
    final analytics = QuizPedagogyAnalytics.withLogger((
      name, {
      params,
    }) async {
      events[name] = params;
    });
    final questions = [_question, _advancedCuratedQuestion];

    await analytics.logSessionStarted(
      mode: QuizMode.mixed,
      questions: questions,
    );
    await analytics.logSessionCompleted(
      mode: QuizMode.mixed,
      questions: questions,
      score: 1,
      duration: const Duration(seconds: 42),
    );

    expect(events['quiz_session_start'], {
      'quiz_mode': 'mixed',
      'total': 2,
      'basic_count': 1,
      'intermediate_count': 0,
      'advanced_count': 1,
      'curated_count': 1,
      'generated_count': 1,
    });
    expect(events['quiz_session_complete'], {
      'quiz_mode': 'mixed',
      'score': 1,
      'total': 2,
      'duration_seconds': 42,
      'basic_count': 1,
      'intermediate_count': 0,
      'advanced_count': 1,
      'curated_count': 1,
      'generated_count': 1,
    });
  });

  test('registra un abandono con el avance alcanzado', () async {
    String? eventName;
    Map<String, Object>? eventParams;
    final analytics = QuizPedagogyAnalytics.withLogger((
      name, {
      params,
    }) async {
      eventName = name;
      eventParams = params;
    });

    await analytics.logSessionAbandoned(
      mode: QuizMode.elementCategories,
      total: 10,
      answeredCount: 4,
      duration: const Duration(seconds: 75),
    );

    expect(eventName, 'quiz_session_abandon');
    expect(eventParams, {
      'quiz_mode': 'elementCategories',
      'total': 10,
      'answered_count': 4,
      'duration_seconds': 75,
    });
  });
}

const _question = Question(
  itemId: 'water',
  itemType: 'compound',
  questionType: 'formula_to_name',
  prompt: '¿Qué compuesto representa H₂O?',
  options: ['Agua', 'Metano', 'Amoníaco', 'Etanol'],
  correctIndex: 0,
  explanation: 'H₂O representa al agua.',
  difficulty: 'basic',
);

const _advancedCuratedQuestion = Question(
  questionId: 'curated-stoichiometry-01',
  itemId: 'methane',
  itemType: 'compound',
  questionType: 'curated_stoichiometry',
  prompt: 'Pregunta de estequiometría',
  options: ['A', 'B', 'C', 'D'],
  correctIndex: 0,
  explanation: 'Explicación.',
  difficulty: 'advanced',
  source: 'curated',
);
