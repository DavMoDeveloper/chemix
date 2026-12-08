import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

import '../../compounds/data/compounds_repository.dart';
import '../../elements/data/elements_repository.dart';
import '../../premium/bloc/premium_bloc.dart';
import '../../premium/bloc/premium_state.dart';
import '../../progress/bloc/progress_bloc.dart';
import '../../progress/bloc/progress_event.dart';
import '../../progress/data/progress_repository.dart';
import '../data/review_service.dart';
import '../domain/quiz_generator.dart';
import 'quiz_event.dart';
import 'quiz_state.dart';
import '../data/curated_question_repository.dart';
import '../data/quiz_pedagogy_analytics.dart';
import '../domain/question.dart';
import '../domain/quiz_selection_service.dart';
import '../domain/quiz_session_summary.dart';
import '../domain/quick_quiz_content.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  static const int premiumNudgeThreshold = 3;
  static const int firstDayFreeQuizLimit = 7;
  static const int dailyFreeQuizLimit = 3;
  static const String _firstQuizDateKey = 'quiz_first_quiz_date';
  static const String _dailyQuizDateKey = 'quiz_daily_quiz_date';
  static const String _dailyQuizCountKey = 'quiz_daily_quiz_count';

  final ElementsRepository elementsRepo;
  final CompoundsRepository compoundsRepo;
  final PremiumBloc premiumBloc;
  final ProgressBloc progressBloc;
  final ProgressRepository progressRepo;
  final ReviewService reviewService;
  final QuizPedagogyAnalytics pedagogyAnalytics;

  bool _isReviewMode = false;
  QuizMode _activeMode = QuizMode.mixed;
  DateTime? _sessionStartedAt;
  bool _finishingSession = false;
  final Set<String> _reviewSolvedKeys = {};

  final CuratedQuestionRepository curatedQuestionRepo;

  QuizBloc({
    required this.elementsRepo,
    required this.compoundsRepo,
    required this.premiumBloc,
    required this.progressBloc,
    required this.progressRepo,
    required this.reviewService,
    required this.curatedQuestionRepo,
    required this.pedagogyAnalytics,
  }) : super(QuizInitial()) {
    on<QuizStarted>(_onStarted);
    on<ReviewQuizStarted>(_onReviewStarted);
    on<AnswerSelected>(_onAnswer);
    on<NextQuestion>(_onNext);
    on<QuizFinished>(_onFinished);
    on<QuizAbandoned>(_onAbandoned);
  }

  Future<List<Question>> _loadCuratedQuestions(
    QuizMode mode, {
    Set<String> allowedMasteryKeys = const {},
    String? targetElementId,
  }) async {
    try {
      final curated = switch (mode) {
        QuizMode.elementsBasics =>
          await curatedQuestionRepo.getForModule('elementsBasics'),
        QuizMode.elementCategories =>
          await curatedQuestionRepo.getForModule('elementCategories'),
        QuizMode.compounds =>
          await curatedQuestionRepo.getForModule('compounds'),
        QuizMode.mixed ||
        QuizMode.reviewDue =>
          await curatedQuestionRepo.getAll(),
      };

      final questions =
          curated.map((question) => question.toQuestion()).toList();

      if (targetElementId != null && targetElementId.trim().isNotEmpty) {
        questions.removeWhere(
          (question) =>
              question.itemType != 'element' ||
              !question.allItemIds.contains(targetElementId),
        );
      }

      if (mode != QuizMode.reviewDue) return questions;

      return questions
          .where(
            (question) => question.masteryKeys.any(
              allowedMasteryKeys.contains,
            ),
          )
          .toList();
    } catch (error, stackTrace) {
      debugPrint(
        'No se pudo cargar el banco editorial: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      return const [];
    }
  }

  Future<void> _onReviewStarted(
    ReviewQuizStarted event,
    Emitter<QuizState> emit,
  ) async {
    try {
      await _startReview(event, emit);
    } catch (error, stackTrace) {
      _logLoadFailure('repaso', error, stackTrace);
      emit(QuizLoadFailure(
        'No se pudo cargar el repaso. Inténtalo nuevamente.',
      ));
    }
  }

  Future<void> _startReview(
    ReviewQuizStarted event,
    Emitter<QuizState> emit,
  ) async {
    _isReviewMode = true;
    _activeMode = QuizMode.reviewDue;
    _sessionStartedAt = null;
    _reviewSolvedKeys.clear();

    final targetKeys = event.targetMasteryKeys ??
        {
          ...await reviewService.getWrongMasteryKeys(),
          ...await progressRepo.dueMasteryKeys(),
        };

    final prioritizedKeys = event.prioritizedMasteryKeys ?? targetKeys.toList();

    if (targetKeys.isEmpty) {
      emit(QuizLocked('Aún no tienes repasos pendientes.'));
      return;
    }

    final elements = await elementsRepo.getAll();
    final compounds = await compoundsRepo.getAll();
    final generatedQuestions = QuizGenerator.generate(
      elements: elements,
      compounds: compounds,
      mode: QuizMode.reviewDue,
      allowedMasteryKeys: targetKeys,
      total: null,
    );

    final curatedQuestions = await _loadCuratedQuestions(
      QuizMode.reviewDue,
      allowedMasteryKeys: targetKeys,
    );

    final questions = QuizSelectionService.select(
      generatedQuestions: generatedQuestions,
      curatedQuestions: curatedQuestions,
      total: 10,
      maxCurated: 3,
    ).toList();

    final priority = {
      for (var index = 0; index < prioritizedKeys.length; index++)
        prioritizedKeys[index]: index,
    };
    questions.sort((a, b) {
      final aPriority = a.masteryKeys
          .map((key) => priority[key] ?? priority.length)
          .reduce((left, right) => left < right ? left : right);
      final bPriority = b.masteryKeys
          .map((key) => priority[key] ?? priority.length)
          .reduce((left, right) => left < right ? left : right);
      return aPriority.compareTo(bPriority);
    });

    if (questions.isEmpty) {
      emit(QuizLocked('No hay preguntas disponibles para tu repaso.'));
      return;
    }

    _beginSession(questions);
    emit(QuizInProgress(index: 0, questions: questions, correctCount: 0));
  }

  Future<void> _onStarted(QuizStarted event, Emitter<QuizState> emit) async {
    try {
      await _startQuiz(event, emit);
    } catch (error, stackTrace) {
      _logLoadFailure('quiz', error, stackTrace);
      emit(QuizLoadFailure(
        'No se pudo cargar el quiz. Inténtalo nuevamente.',
      ));
    }
  }

  Future<void> _startQuiz(
    QuizStarted event,
    Emitter<QuizState> emit,
  ) async {
    _isReviewMode = false;
    _activeMode = event.mode;
    _sessionStartedAt = null;
    _reviewSolvedKeys.clear();
    final isPremium = premiumBloc.state is PremiumActive;
    SharedPreferences? freeQuizPreferences;
    _FreeQuizQuota? freeQuizQuota;

    if (!isPremium) {
      freeQuizPreferences = await SharedPreferences.getInstance();
      freeQuizQuota = _checkFreeQuizQuota(freeQuizPreferences);
      if (!freeQuizQuota.allowed) {
        final diff = _timeUntilTomorrow();
        final h = diff.inHours;
        final m = diff.inMinutes % 60;
        emit(QuizLocked(
          'Límite diario alcanzado.\n'
          'Hoy usaste ${freeQuizQuota.limit}/${freeQuizQuota.limit} quizzes gratis.\n'
          'Vuelve en ${h}h ${m}min.\n'
          'O hazte Premium para quizzes ilimitados.',
          showPremiumAction: true,
        ));
        return;
      }
    }

    final isQuickQuiz = event.mode == QuizMode.mixed &&
        (event.targetElementId == null ||
            event.targetElementId!.trim().isEmpty);
    final allElements = await elementsRepo.getAll();
    final allCompounds = await compoundsRepo.getAll();
    final elements =
        isQuickQuiz ? QuickQuizContent.elements(allElements) : allElements;
    final compounds =
        isQuickQuiz ? QuickQuizContent.compounds(allCompounds) : allCompounds;
    final generatedQuestions = QuizGenerator.generate(
      elements: allElements,
      compounds: allCompounds,
      mode: event.mode,
      targetElementId: event.targetElementId,
      introductoryMixed: isQuickQuiz,
      total: null,
    );

    final loadedCuratedQuestions = await _loadCuratedQuestions(
      event.mode,
      targetElementId: event.targetElementId,
    );
    final curatedQuestions = isQuickQuiz
        ? loadedCuratedQuestions
            .where((question) => QuickQuizContent.accepts(
                  question,
                  elements: elements,
                  compounds: compounds,
                ))
            .toList()
        : loadedCuratedQuestions;
    final eligibleGeneratedQuestions = isQuickQuiz
        ? generatedQuestions
            .where((question) => QuickQuizContent.accepts(
                  question,
                  elements: elements,
                  compounds: compounds,
                ))
            .toList()
        : generatedQuestions;
    final priorityMasteryKeys = await _loadPriorityMasteryKeys();

    final questions = QuizSelectionService.select(
      generatedQuestions: eligibleGeneratedQuestions,
      curatedQuestions: curatedQuestions,
      total: 10,
      maxCurated: 3,
      priorityMasteryKeys: priorityMasteryKeys,
      basicOnly: isQuickQuiz,
    );

    if (questions.isEmpty) {
      emit(QuizLocked('No hay preguntas disponibles para este quiz.'));
      return;
    }

    if (freeQuizPreferences != null && freeQuizQuota != null) {
      await _commitFreeQuizQuota(freeQuizPreferences, freeQuizQuota);
    }

    _beginSession(questions);
    emit(QuizInProgress(
      index: 0,
      questions: questions,
      correctCount: 0,
      wrongCount: 0,
    ));
  }

  void _logLoadFailure(
    String source,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('No se pudo cargar el $source: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  Future<Set<String>> _loadPriorityMasteryKeys() async {
    final keys = <String>{};

    try {
      keys.addAll(await reviewService.getWrongMasteryKeys());
    } catch (error) {
      debugPrint('No se pudieron cargar los errores prioritarios: $error');
    }

    try {
      keys.addAll(await progressRepo.dueMasteryKeys());
    } catch (error) {
      debugPrint('No se pudieron cargar los repasos prioritarios: $error');
    }

    return keys;
  }

  Future<void> _onAnswer(
    AnswerSelected e,
    Emitter<QuizState> emit,
  ) async {
    final s = state;
    if (s is! QuizInProgress || s.selected != null) return;

    final question = s.current;
    final wasCorrect = e.index == question.correctIndex;

    unawaited(
      pedagogyAnalytics.logAnswer(
        question: question,
        mode: _activeMode,
        isCorrect: wasCorrect,
      ),
    );

    if (!wasCorrect) {
      await reviewService.addWrongQuestion(question, e.index);
    }

    if (_isReviewMode && wasCorrect) {
      _reviewSolvedKeys.addAll(question.masteryKeys);
    }

    final newWrong = wasCorrect ? s.wrongCount : s.wrongCount + 1;
    final updatedCorrectIds = [
      ...s.correctElementIds,
      if (wasCorrect && question.itemType == 'element') ...question.allItemIds,
    ];
    final answers = [
      ...s.answers,
      QuizAnswerRecord(question: question, selectedIndex: e.index),
    ];

    emit(QuizInProgress(
      index: s.index,
      questions: s.questions,
      correctCount: s.correctCount + (wasCorrect ? 1 : 0),
      selected: e.index,
      wrongCount: newWrong,
      correctElementIds: updatedCorrectIds,
      answers: answers,
    ));
  }

  void _onNext(NextQuestion e, Emitter<QuizState> emit) {
    final s = state;
    if (s is! QuizInProgress) return;
    if (s.index + 1 >= s.questions.length) {
      add(QuizFinished());
    } else {
      emit(QuizInProgress(
        index: s.index + 1,
        questions: s.questions,
        correctCount: s.correctCount,
        wrongCount: s.wrongCount,
        correctElementIds: s.correctElementIds,
        answers: s.answers,
      ));
    }
  }

  Future<void> _onFinished(
    QuizFinished e,
    Emitter<QuizState> emit,
  ) async {
    final s = state;
    if (s is! QuizInProgress ||
        _sessionStartedAt == null ||
        _finishingSession) {
      return;
    }
    _finishingSession = true;
    try {
      if (_isReviewMode && _reviewSolvedKeys.isNotEmpty) {
        await reviewService.removeMany(_reviewSolvedKeys);
      }
      if (_sessionStartedAt == null) return;

      progressBloc.add(ProgressUpdatedAfterQuiz(
        score: s.correctCount,
        total: s.questions.length,
        correctElementIds: s.correctElementIds,
        answers: s.answers,
      ));
      final duration = _sessionDuration;
      _sessionStartedAt = null;
      unawaited(pedagogyAnalytics.logSessionCompleted(
        mode: _activeMode,
        questions: s.questions,
        score: s.correctCount,
        duration: duration,
      ));

      final summary = QuizSessionSummary.fromAnswers(s.answers);
      emit(QuizCompleted(
        score: s.correctCount,
        total: s.questions.length,
        showPremiumInvite: s.wrongCount >= premiumNudgeThreshold &&
            premiumBloc.state is! PremiumActive,
        reinforcedTopics: summary.reinforcedTopics,
        pendingTopics: summary.pendingTopics,
      ));
    } finally {
      _finishingSession = false;
    }
  }

  void _onAbandoned(QuizAbandoned event, Emitter<QuizState> emit) {
    final current = state;
    if (current is! QuizInProgress || _sessionStartedAt == null) return;

    final duration = _sessionDuration;
    _sessionStartedAt = null;
    unawaited(
      pedagogyAnalytics.logSessionAbandoned(
        mode: _activeMode,
        total: current.questions.length,
        answeredCount: current.answers.length,
        duration: duration,
      ),
    );
  }

  void _beginSession(List<Question> questions) {
    _finishingSession = false;
    _sessionStartedAt = DateTime.now();
    unawaited(
      pedagogyAnalytics.logSessionStarted(
        mode: _activeMode,
        questions: questions,
      ),
    );
  }

  Duration get _sessionDuration {
    final startedAt = _sessionStartedAt;
    if (startedAt == null) return Duration.zero;
    return DateTime.now().difference(startedAt);
  }

  _FreeQuizQuota _checkFreeQuizQuota(SharedPreferences prefs) {
    final today = _dateKey(DateTime.now());
    final firstQuizDate = prefs.getString(_firstQuizDateKey) ?? today;
    final storedDate = prefs.getString(_dailyQuizDateKey);

    final limit =
        firstQuizDate == today ? firstDayFreeQuizLimit : dailyFreeQuizLimit;
    final currentCount =
        storedDate == today ? prefs.getInt(_dailyQuizCountKey) ?? 0 : 0;

    return _FreeQuizQuota(
      allowed: currentCount < limit,
      limit: limit,
      date: today,
      nextCount: currentCount + 1,
      shouldSetFirstQuizDate: !prefs.containsKey(_firstQuizDateKey),
    );
  }

  Future<void> _commitFreeQuizQuota(
    SharedPreferences prefs,
    _FreeQuizQuota quota,
  ) async {
    if (quota.shouldSetFirstQuizDate) {
      await prefs.setString(_firstQuizDateKey, quota.date);
    }

    await prefs.setString(_dailyQuizDateKey, quota.date);
    await prefs.setInt(_dailyQuizCountKey, quota.nextCount);
  }

  Duration _timeUntilTomorrow() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _FreeQuizQuota {
  final bool allowed;
  final int limit;
  final String date;
  final int nextCount;
  final bool shouldSetFirstQuizDate;

  const _FreeQuizQuota({
    required this.allowed,
    required this.limit,
    required this.date,
    required this.nextCount,
    required this.shouldSetFirstQuizDate,
  });
}
