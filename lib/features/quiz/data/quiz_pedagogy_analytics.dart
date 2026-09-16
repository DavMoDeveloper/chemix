import 'package:flutter/foundation.dart';

import '../../../core/analytics/analytics_service.dart';
import '../domain/question.dart';
import '../domain/quiz_generator.dart';

typedef AnalyticsEventLogger = Future<void> Function(
  String name, {
  Map<String, Object>? params,
});

class QuizPedagogyAnalytics {
  final AnalyticsEventLogger _logEvent;

  QuizPedagogyAnalytics({required AnalyticsService analytics})
      : _logEvent = analytics.logEvent;

  QuizPedagogyAnalytics.withLogger(AnalyticsEventLogger logger)
      : _logEvent = logger;

  Future<void> logAnswer({
    required Question question,
    required QuizMode mode,
    required bool isCorrect,
  }) async {
    try {
      await _logEvent(
        'quiz_answer',
        params: {
          'question_id': question.stableId,
          'item_type': question.itemType,
          'question_type': question.questionType,
          'difficulty': question.resolvedDifficulty,
          'source': question.source,
          'quiz_mode': mode.name,
          'is_correct': isCorrect ? 1 : 0,
        },
      );
    } catch (error) {
      debugPrint('No se pudo registrar la métrica del quiz: $error');
    }
  }

  Future<void> logSessionStarted({
    required QuizMode mode,
    required List<Question> questions,
  }) {
    return _safeLog('quiz_session_start', {
      'quiz_mode': mode.name,
      'total': questions.length,
      ..._questionDistribution(questions),
    });
  }

  Future<void> logSessionCompleted({
    required QuizMode mode,
    required List<Question> questions,
    required int score,
    required Duration duration,
  }) {
    return _safeLog('quiz_session_complete', {
      'quiz_mode': mode.name,
      'score': score,
      'total': questions.length,
      'duration_seconds': duration.inSeconds,
      ..._questionDistribution(questions),
    });
  }

  Future<void> logSessionAbandoned({
    required QuizMode mode,
    required int total,
    required int answeredCount,
    required Duration duration,
  }) {
    return _safeLog('quiz_session_abandon', {
      'quiz_mode': mode.name,
      'total': total,
      'answered_count': answeredCount,
      'duration_seconds': duration.inSeconds,
    });
  }

  Map<String, Object> _questionDistribution(List<Question> questions) {
    int countDifficulty(String difficulty) => questions
        .where((question) => question.resolvedDifficulty == difficulty)
        .length;
    int countSource(String source) =>
        questions.where((question) => question.source == source).length;

    return {
      'basic_count': countDifficulty('basic'),
      'intermediate_count': countDifficulty('intermediate'),
      'advanced_count': countDifficulty('advanced'),
      'curated_count': countSource('curated'),
      'generated_count': countSource('generated'),
    };
  }

  Future<void> _safeLog(String name, Map<String, Object> params) async {
    try {
      await _logEvent(name, params: params);
    } catch (error) {
      debugPrint('No se pudo registrar la métrica del quiz: $error');
    }
  }
}
