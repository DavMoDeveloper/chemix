import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chemix/features/progress/bloc/progress_state.dart';
import 'package:chemix/features/quiz/data/review_preview_service.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:chemix/features/compounds/data/compounds_repository.dart';
import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/premium/bloc/premium_bloc.dart';
import 'package:chemix/features/premium/bloc/premium_state.dart';
import 'package:chemix/features/progress/bloc/progress_bloc.dart';
import 'package:chemix/features/progress/bloc/progress_event.dart';
import 'package:chemix/features/progress/data/progress_repository.dart';
import 'package:chemix/features/quiz/bloc/quiz_bloc.dart';
import 'package:chemix/features/quiz/bloc/quiz_event.dart';
import 'package:chemix/features/quiz/bloc/quiz_state.dart';
import 'package:chemix/features/quiz/data/curated_question.dart';
import 'package:chemix/features/quiz/data/curated_question_repository.dart';
import 'package:chemix/features/quiz/data/quiz_pedagogy_analytics.dart';
import 'package:chemix/features/quiz/data/review_service.dart';
import 'package:chemix/features/quiz/domain/question.dart';
import 'package:chemix/features/quiz/domain/quiz_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockElementsRepository extends Mock implements ElementsRepository {}

class _MockCompoundsRepository extends Mock implements CompoundsRepository {}

class _MockCuratedQuestionRepository extends Mock
    implements CuratedQuestionRepository {}

class _MockPremiumBloc extends Mock implements PremiumBloc {}

class _MockProgressBloc extends Mock implements ProgressBloc {}

class _MockProgressRepository extends Mock implements ProgressRepository {}

class _MockReviewService extends Mock implements ReviewService {}

class _MockQuizPedagogyAnalytics extends Mock
    implements QuizPedagogyAnalytics {}

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockFirestore extends Mock implements FirebaseFirestore {}

void main() {
  late _MockElementsRepository elementsRepository;
  late _MockCompoundsRepository compoundsRepository;
  late _MockCuratedQuestionRepository curatedRepository;
  late _MockPremiumBloc premiumBloc;
  late _MockProgressBloc progressBloc;
  late _MockProgressRepository progressRepository;
  late _MockReviewService reviewService;
  late _MockQuizPedagogyAnalytics pedagogyAnalytics;

  setUpAll(() {
    registerFallbackValue(_fallbackQuestion);
    registerFallbackValue(QuizMode.mixed);
    registerFallbackValue(<Question>[]);
    registerFallbackValue(Duration.zero);
    registerFallbackValue(ProgressStarted());
    registerFallbackValue(<String>{});
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    elementsRepository = _MockElementsRepository();
    compoundsRepository = _MockCompoundsRepository();
    curatedRepository = _MockCuratedQuestionRepository();
    premiumBloc = _MockPremiumBloc();
    progressBloc = _MockProgressBloc();
    progressRepository = _MockProgressRepository();
    reviewService = _MockReviewService();
    pedagogyAnalytics = _MockQuizPedagogyAnalytics();

    when(() => premiumBloc.state).thenReturn(PremiumActive());
    when(() => elementsRepository.getAll()).thenAnswer(
      (_) async => _elements,
    );
    when(() => compoundsRepository.getAll()).thenAnswer(
      (_) async => _compounds,
    );
    when(
      () => reviewService.getWrongMasteryKeys(),
    ).thenAnswer((_) async => <String>{});
    when(
      () => progressRepository.dueMasteryKeys(),
    ).thenAnswer((_) async => <String>{});
    when(
      () => pedagogyAnalytics.logAnswer(
        question: any(named: 'question'),
        mode: any(named: 'mode'),
        isCorrect: any(named: 'isCorrect'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => pedagogyAnalytics.logSessionStarted(
        mode: any(named: 'mode'),
        questions: any(named: 'questions'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => pedagogyAnalytics.logSessionCompleted(
        mode: any(named: 'mode'),
        questions: any(named: 'questions'),
        score: any(named: 'score'),
        duration: any(named: 'duration'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => pedagogyAnalytics.logSessionAbandoned(
        mode: any(named: 'mode'),
        total: any(named: 'total'),
        answeredCount: any(named: 'answeredCount'),
        duration: any(named: 'duration'),
      ),
    ).thenAnswer((_) async {});
  });

  QuizBloc buildBloc() {
    return QuizBloc(
      elementsRepo: elementsRepository,
      compoundsRepo: compoundsRepository,
      premiumBloc: premiumBloc,
      progressBloc: progressBloc,
      progressRepo: progressRepository,
      reviewService: reviewService,
      curatedQuestionRepo: curatedRepository,
      pedagogyAnalytics: pedagogyAnalytics,
    );
  }

  Future<void> answerWrong(QuizBloc bloc, int count) async {
    for (var index = 0; index < count; index++) {
      final current = bloc.state as QuizInProgress;
      final answered = bloc.stream.firstWhere(
        (state) =>
            state is QuizInProgress &&
            state.index == index &&
            state.selected != null,
      );
      bloc.add(AnswerSelected(
          (current.current.correctIndex + 1) % current.current.options.length));
      await answered;
      if (index + 1 < count) {
        final next = bloc.stream.firstWhere(
          (state) =>
              state is QuizInProgress &&
              state.index == index + 1 &&
              state.selected == null,
        );
        bloc.add(NextQuestion());
        await next;
      }
    }
  }

  for (final mode in [
    QuizMode.mixed,
    QuizMode.elementsBasics,
    QuizMode.elementCategories,
    QuizMode.compounds
  ]) {
    test('completion refreshes real persisted progress for ${mode.name}',
        () async {
      final auth = _MockAuth();
      final firestore = _MockFirestore();
      final repository = ProgressRepository(auth: auth, firestore: firestore);
      final reviews = ReviewService(auth: auth, firestore: firestore);
      final progress = ProgressBloc(
          repo: repository,
          reviewPreviewService: ReviewPreviewService(
              reviewService: reviews, progressRepository: repository));
      final quiz = QuizBloc(
          elementsRepo: elementsRepository,
          compoundsRepo: compoundsRepository,
          premiumBloc: premiumBloc,
          progressBloc: progress,
          progressRepo: repository,
          reviewService: reviews,
          curatedQuestionRepo: curatedRepository,
          pedagogyAnalytics: pedagogyAnalytics);
      when(() => curatedRepository.getForModule(any()))
          .thenAnswer((_) async => []);
      when(() => curatedRepository.getAll()).thenAnswer((_) async => []);
      quiz.add(QuizStarted(mode: mode));
      await quiz.stream.firstWhere((s) => s is QuizInProgress);
      final count = (quiz.state as QuizInProgress).questions.length;
      final loaded = progress.stream.firstWhere((s) => s is ProgressLoaded);
      var expectedWrongCount = 0;
      for (var i = 0; i < count; i++) {
        final current = quiz.state as QuizInProgress;
        if (i < 4 && current.current.options.length > 1) {
          expectedWrongCount += current.current.masteryKeys.length;
        }
        quiz.add(AnswerSelected(i < 4
            ? (current.current.correctIndex + 1) %
                current.current.options.length
            : current.current.correctIndex));
        await quiz.stream
            .firstWhere((s) => s is QuizInProgress && s.selected != null);
        final advanced = quiz.stream.firstWhere((s) =>
            s is QuizCompleted || (s is QuizInProgress && s.selected == null));
        quiz.add(NextQuestion());
        await advanced;
      }
      final state = await loaded as ProgressLoaded;
      final mistakes = await reviews.getWrongMasteryKeys();
      expect(mistakes, isNotEmpty);
      expect(state.reviewPreview!.masteryKeys,
          mistakes.union(state.data.dueMasteryKeys));
      expect(state.data.quizzesCompleted, 1);
      expect(state.data.streak, 1);
      expect(state.data.masteryItems, isNotEmpty);
      expect(state.data.topics, isNotEmpty);
      expect(
          state.data.masteryItems
              .fold<int>(0, (total, item) => total + item.wrongCount),
          expectedWrongCount);
      await quiz.close();
      await progress.close();
    });
  }

  test('review publishes only remaining mistakes after consolidation',
      () async {
    final auth = _MockAuth();
    final firestore = _MockFirestore();
    final repository = ProgressRepository(auth: auth, firestore: firestore);
    final reviews = ReviewService(auth: auth, firestore: firestore);
    await reviews.addWrongQuestion(
        _curatedCompoundQuestion.toQuestion(),
        (_curatedCompoundQuestion.correctIndex + 1) %
            _curatedCompoundQuestion.options.length);
    final progress = ProgressBloc(
        repo: repository,
        reviewPreviewService: ReviewPreviewService(
            reviewService: reviews, progressRepository: repository));
    final quiz = QuizBloc(
        elementsRepo: elementsRepository,
        compoundsRepo: compoundsRepository,
        premiumBloc: premiumBloc,
        progressBloc: progress,
        progressRepo: repository,
        reviewService: reviews,
        curatedQuestionRepo: curatedRepository,
        pedagogyAnalytics: pedagogyAnalytics);
    when(() => curatedRepository.getAll())
        .thenAnswer((_) async => [_curatedCompoundQuestion]);
    quiz.add(ReviewQuizStarted());
    await quiz.stream.firstWhere((s) => s is QuizInProgress);
    quiz.add(
        AnswerSelected((quiz.state as QuizInProgress).current.correctIndex));
    await quiz.stream
        .firstWhere((s) => s is QuizInProgress && s.selected != null);
    final loaded = progress.stream.firstWhere((s) => s is ProgressLoaded);
    quiz.add(NextQuestion());
    final state = await loaded as ProgressLoaded;
    expect(await reviews.getWrongMasteryKeys(), isEmpty);
    expect(state.reviewPreview!.pendingCount, 0);
    expect(state.data.quizzesCompleted, 1);
    expect(state.data.masteryItems.single.correctCount, 1);
    await quiz.close();
    await progress.close();
  });
  blocTest<QuizBloc, QuizState>(
    'combina preguntas editoriales y generadas del módulo seleccionado',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer(
        (_) async => [_curatedCompoundQuestion],
      );
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [
      isA<QuizInProgress>()
          .having(
            (state) => state.questions.length,
            'cantidad de preguntas',
            10,
          )
          .having(
            (state) => state.questions.any(
              (question) => question.questionId == 'curated-water-formula',
            ),
            'incluye la pregunta editorial',
            isTrue,
          )
          .having(
            (state) => state.questions.any(
              (question) => question.source == 'generated',
            ),
            'incluye preguntas generadas',
            isTrue,
          ),
    ],
    verify: (_) {
      verify(
        () => curatedRepository.getForModule('compounds'),
      ).called(1);
      verify(() => reviewService.getWrongMasteryKeys()).called(1);
      verify(() => progressRepository.dueMasteryKeys()).called(1);
      verify(
        () => pedagogyAnalytics.logSessionStarted(
          mode: QuizMode.compounds,
          questions: any(named: 'questions'),
        ),
      ).called(1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'continúa con preguntas generadas si falla el banco editorial',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenThrow(const FormatException('Banco inválido'));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [
      isA<QuizInProgress>()
          .having(
            (state) => state.questions.length,
            'cantidad de preguntas',
            10,
          )
          .having(
            (state) => state.questions.every(
              (question) => question.source == 'generated',
            ),
            'solo contiene preguntas generadas',
            isTrue,
          ),
    ],
  );

  blocTest<QuizBloc, QuizState>(
    'crea un quiz dedicado a un elemento',
    setUp: () {
      when(
        () => curatedRepository.getForModule('elementsBasics'),
      ).thenAnswer((_) async => <CuratedQuestion>[]);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(
      QuizStarted(
        mode: QuizMode.elementsBasics,
        targetElementId: 'H',
      ),
    ),
    expect: () => [
      isA<QuizInProgress>().having(
        (state) => state.questions.every(
          (question) => question.allItemIds.contains('H'),
        ),
        'solo contiene preguntas del elemento',
        isTrue,
      ),
    ],
  );

  blocTest<QuizBloc, QuizState>(
    'bloquea un quiz vacío sin consumir cuota gratuita',
    setUp: () {
      when(() => premiumBloc.state).thenReturn(PremiumFree());
      when(() => elementsRepository.getAll()).thenAnswer(
        (_) async => <ElementItem>[],
      );
      when(() => compoundsRepository.getAll()).thenAnswer(
        (_) async => <CompoundItem>[],
      );
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => <CuratedQuestion>[]);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [
      isA<QuizLocked>()
          .having(
            (state) => state.reason,
            'motivo',
            'No hay preguntas disponibles para este quiz.',
          )
          .having(
            (state) => state.showPremiumAction,
            'acción Premium',
            isFalse,
          ),
    ],
    verify: (_) async {
      final preferences = await SharedPreferences.getInstance();

      expect(preferences.containsKey('quiz_first_quiz_date'), isFalse);
      expect(preferences.containsKey('quiz_daily_quiz_date'), isFalse);
      expect(preferences.containsKey('quiz_daily_quiz_count'), isFalse);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'muestra un error de carga sin consumir cuota gratuita',
    setUp: () {
      when(() => premiumBloc.state).thenReturn(PremiumFree());
      when(() => elementsRepository.getAll()).thenThrow(
        const FormatException('Catálogo inválido'),
      );
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [
      isA<QuizLoadFailure>().having(
        (state) => state.message,
        'mensaje',
        'No se pudo cargar el quiz. Inténtalo nuevamente.',
      ),
    ],
    verify: (_) async {
      final preferences = await SharedPreferences.getInstance();

      expect(preferences.containsKey('quiz_first_quiz_date'), isFalse);
      expect(preferences.containsKey('quiz_daily_quiz_date'), isFalse);
      expect(preferences.containsKey('quiz_daily_quiz_count'), isFalse);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'registra una respuesta correcta e ignora una segunda respuesta',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(QuizStarted(mode: QuizMode.compounds));
      await bloc.stream.firstWhere((state) => state is QuizInProgress);

      final state = bloc.state as QuizInProgress;
      bloc
        ..add(AnswerSelected(state.current.correctIndex))
        ..add(AnswerSelected((state.current.correctIndex + 1) % 4));
    },
    expect: () => [
      isA<QuizInProgress>(),
      isA<QuizInProgress>()
          .having((state) => state.correctCount, 'aciertos', 1)
          .having((state) => state.wrongCount, 'errores', 0)
          .having(
              (state) => state.selected, 'respuesta seleccionada', isNotNull)
          .having((state) => state.answers.length, 'respuestas guardadas', 1),
    ],
    verify: (_) {
      verifyNever(
        () => reviewService.addWrongQuestion(any(), any()),
      );
      verify(
        () => pedagogyAnalytics.logAnswer(
          question: any(named: 'question'),
          mode: QuizMode.compounds,
          isCorrect: true,
        ),
      ).called(1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'registra una respuesta incorrecta en el servicio de repaso',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
      when(
        () => reviewService.addWrongQuestion(any(), any()),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(QuizStarted(mode: QuizMode.compounds));
      await bloc.stream.firstWhere((state) => state is QuizInProgress);

      final state = bloc.state as QuizInProgress;
      bloc.add(AnswerSelected((state.current.correctIndex + 1) % 4));
    },
    expect: () => [
      isA<QuizInProgress>(),
      isA<QuizInProgress>()
          .having((state) => state.correctCount, 'aciertos', 0)
          .having((state) => state.wrongCount, 'errores', 1)
          .having((state) => state.answers.length, 'respuestas guardadas', 1),
    ],
    verify: (_) {
      verify(
        () => reviewService.addWrongQuestion(any(), any()),
      ).called(1);
      verify(
        () => pedagogyAnalytics.logAnswer(
          question: any(named: 'question'),
          mode: QuizMode.compounds,
          isCorrect: false,
        ),
      ).called(1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'propone Premium solo al completar tres respuestas incorrectas',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
      when(
        () => reviewService.addWrongQuestion(any(), any()),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(QuizStarted(mode: QuizMode.compounds));
      await bloc.stream.firstWhere((state) => state is QuizInProgress);
      when(() => premiumBloc.state).thenReturn(PremiumFree());

      for (var errorCount = 1; errorCount <= 3; errorCount++) {
        final state = bloc.state as QuizInProgress;
        bloc.add(AnswerSelected((state.current.correctIndex + 1) % 4));
        await bloc.stream.firstWhere(
          (next) => next is QuizInProgress && next.wrongCount == errorCount,
        );

        if (errorCount < 3) {
          bloc.add(NextQuestion());
          await bloc.stream.firstWhere(
            (next) =>
                next is QuizInProgress &&
                next.index == errorCount &&
                next.selected == null,
          );
        }
      }
      bloc.add(QuizFinished());
    },
    skip: 5,
    expect: () => [
      isA<QuizInProgress>()
          .having((state) => state.wrongCount, 'errores', 3)
          .having((state) => state.selected, 'respuesta visible', isNotNull),
      isA<QuizCompleted>()
          .having((state) => state.showPremiumInvite, 'invitación', isTrue),
    ],
    verify: (_) {
      verify(
        () => reviewService.addWrongQuestion(any(), any()),
      ).called(3);
    },
  );

  test('Premium no recibe la invitación al terminar con errores', () async {
    when(() => curatedRepository.getForModule('compounds'))
        .thenAnswer((_) async => [_curatedCompoundQuestion]);
    when(() => reviewService.addWrongQuestion(any(), any()))
        .thenAnswer((_) async {});
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(QuizStarted(mode: QuizMode.compounds));
    await bloc.stream.firstWhere((state) => state is QuizInProgress);
    await answerWrong(bloc, 3);
    final completed = bloc.stream.firstWhere((state) => state is QuizCompleted);
    bloc.add(QuizFinished());

    expect((await completed as QuizCompleted).showPremiumInvite, isFalse);
  });

  test('un error en Repaso de hoy permite continuar sin invitación', () async {
    final question = _curatedCompoundQuestion.toQuestion();
    when(() => reviewService.getWrongMasteryKeys())
        .thenAnswer((_) async => {question.masteryKey});
    when(() => curatedRepository.getAll())
        .thenAnswer((_) async => [_curatedCompoundQuestion]);
    when(() => reviewService.addWrongQuestion(any(), any()))
        .thenAnswer((_) async {});
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(ReviewQuizStarted());
    await bloc.stream.firstWhere((state) => state is QuizInProgress);
    await answerWrong(bloc, 1);
    final answered = bloc.state as QuizInProgress;
    expect(answered.current.explanation, isNotEmpty);
    expect(answered.selected, isNotNull);
    expect(answered.wrongCount, 1);
    final completed = bloc.stream.firstWhere((state) => state is QuizCompleted);
    bloc.add(QuizFinished());
    expect((await completed as QuizCompleted).showPremiumInvite, isFalse);
    verify(() => progressBloc.add(any())).called(1);
  });

  test('abandonar después de errores no genera resultados ni invitación',
      () async {
    when(() => premiumBloc.state).thenReturn(PremiumFree());
    when(() => curatedRepository.getForModule('compounds'))
        .thenAnswer((_) async => [_curatedCompoundQuestion]);
    when(() => reviewService.addWrongQuestion(any(), any()))
        .thenAnswer((_) async {});
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(QuizStarted(mode: QuizMode.compounds));
    await bloc.stream.firstWhere((state) => state is QuizInProgress);
    await answerWrong(bloc, 3);
    bloc.add(QuizAbandoned());
    bloc.add(QuizFinished());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state, isA<QuizInProgress>());
    verifyNever(() => progressBloc.add(any()));
    verifyNever(() => pedagogyAnalytics.logSessionCompleted(
          mode: any(named: 'mode'),
          questions: any(named: 'questions'),
          score: any(named: 'score'),
          duration: any(named: 'duration'),
        ));
  });

  blocTest<QuizBloc, QuizState>(
    'finaliza el quiz y envía el resultado al ProgressBloc',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(QuizStarted(mode: QuizMode.compounds));
      await bloc.stream.firstWhere((state) => state is QuizInProgress);

      final state = bloc.state as QuizInProgress;
      bloc.add(AnswerSelected(state.current.correctIndex));
      await bloc.stream.firstWhere(
        (next) => next is QuizInProgress && next.selected != null,
      );
      bloc.add(QuizFinished());
    },
    skip: 2,
    expect: () => [
      isA<QuizCompleted>()
          .having((state) => state.score, 'puntaje', 1)
          .having((state) => state.total, 'total', 10)
          .having(
            (state) => state.reinforcedTopics,
            'temas reforzados',
            isNotEmpty,
          )
          .having((state) => state.pendingTopics, 'temas pendientes', isEmpty),
    ],
    verify: (_) {
      final captured = verify(
        () => progressBloc.add(captureAny()),
      ).captured;
      final event = captured.single as ProgressUpdatedAfterQuiz;

      expect(event.score, 1);
      expect(event.total, 10);
      expect(event.answers, hasLength(1));
      verify(
        () => pedagogyAnalytics.logSessionCompleted(
          mode: QuizMode.compounds,
          questions: any(named: 'questions'),
          score: 1,
          duration: any(named: 'duration'),
        ),
      ).called(1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'registra el abandono de una sesión iniciada',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(QuizStarted(mode: QuizMode.compounds));
      await bloc.stream.firstWhere((state) => state is QuizInProgress);
      bloc.add(QuizAbandoned());
    },
    expect: () => [isA<QuizInProgress>()],
    verify: (_) {
      verify(
        () => pedagogyAnalytics.logSessionAbandoned(
          mode: QuizMode.compounds,
          total: 10,
          answeredCount: 0,
          duration: any(named: 'duration'),
        ),
      ).called(1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'bloquea el modo de repaso cuando no hay preguntas pendientes',
    setUp: () {
      when(
        () => reviewService.getWrongMasteryKeys(),
      ).thenAnswer((_) async => <String>{});
      when(
        () => progressRepository.dueMasteryKeys(),
      ).thenAnswer((_) async => <String>{});
    },
    build: buildBloc,
    act: (bloc) => bloc.add(ReviewQuizStarted()),
    expect: () => [
      isA<QuizLocked>()
          .having(
            (state) => state.reason,
            'motivo',
            'Aún no tienes repasos pendientes.',
          )
          .having(
            (state) => state.showPremiumAction,
            'acción Premium',
            isFalse,
          ),
    ],
    verify: (_) {
      verifyNever(() => elementsRepository.getAll());
      verifyNever(() => compoundsRepository.getAll());
    },
  );

  blocTest<QuizBloc, QuizState>(
    'carga una pregunta editorial pendiente en el modo de repaso',
    setUp: () {
      when(
        () => reviewService.getWrongMasteryKeys(),
      ).thenAnswer(
        (_) async => {'compound:water:curated_formula'},
      );
      when(
        () => progressRepository.dueMasteryKeys(),
      ).thenAnswer((_) async => <String>{});
      when(
        () => curatedRepository.getAll(),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(ReviewQuizStarted()),
    expect: () => [
      isA<QuizInProgress>()
          .having(
            (state) => state.questions.length,
            'cantidad de preguntas',
            1,
          )
          .having(
            (state) => state.current.questionId,
            'pregunta pendiente',
            'curated-water-formula',
          ),
    ],
  );

  blocTest<QuizBloc, QuizState>(
    'reutiliza las claves precargadas de la vista previa',
    setUp: () {
      when(
        () => curatedRepository.getAll(),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(
      ReviewQuizStarted(
        targetMasteryKeys: {'compound:water:curated_formula'},
      ),
    ),
    expect: () => [
      isA<QuizInProgress>().having(
        (state) => state.current.questionId,
        'pregunta pendiente',
        'curated-water-formula',
      ),
    ],
    verify: (_) {
      verifyNever(() => reviewService.getWrongMasteryKeys());
      verifyNever(() => progressRepository.dueMasteryKeys());
    },
  );

  blocTest<QuizBloc, QuizState>(
    'muestra un error cuando no puede cargar el repaso',
    setUp: () {
      when(
        () => reviewService.getWrongMasteryKeys(),
      ).thenThrow(const FormatException('Repasos inválidos'));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(ReviewQuizStarted()),
    expect: () => [
      isA<QuizLoadFailure>().having(
        (state) => state.message,
        'mensaje',
        'No se pudo cargar el repaso. Inténtalo nuevamente.',
      ),
    ],
  );

  blocTest<QuizBloc, QuizState>(
    'bloquea un quiz gratuito cuando se alcanzó el límite diario',
    setUp: () {
      final now = DateTime.now();
      final today = '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      SharedPreferences.setMockInitialValues({
        'quiz_first_quiz_date': today,
        'quiz_daily_quiz_date': today,
        'quiz_daily_quiz_count': QuizBloc.firstDayFreeQuizLimit,
      });
      when(() => premiumBloc.state).thenReturn(PremiumFree());
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [
      isA<QuizLocked>()
          .having(
            (state) => state.reason,
            'motivo',
            contains('Límite diario alcanzado.'),
          )
          .having(
            (state) => state.showPremiumAction,
            'acción Premium',
            isTrue,
          ),
    ],
    verify: (_) {
      verifyNever(() => elementsRepository.getAll());
      verifyNever(() => compoundsRepository.getAll());
    },
  );

  blocTest<QuizBloc, QuizState>(
    'reinicia la cuota gratuita cuando cambia el día',
    setUp: () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      SharedPreferences.setMockInitialValues({
        'quiz_first_quiz_date': _dateKey(yesterday),
        'quiz_daily_quiz_date': _dateKey(yesterday),
        'quiz_daily_quiz_count': QuizBloc.dailyFreeQuizLimit,
      });
      when(() => premiumBloc.state).thenReturn(PremiumFree());
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [isA<QuizInProgress>()],
    verify: (_) async {
      final preferences = await SharedPreferences.getInstance();

      expect(preferences.getString('quiz_daily_quiz_date'),
          _dateKey(DateTime.now()));
      expect(preferences.getInt('quiz_daily_quiz_count'), 1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'un usuario Premium no consume cuota gratuita',
    setUp: () {
      when(
        () => curatedRepository.getForModule('compounds'),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(QuizStarted(mode: QuizMode.compounds)),
    expect: () => [isA<QuizInProgress>()],
    verify: (_) async {
      final preferences = await SharedPreferences.getInstance();

      expect(preferences.containsKey('quiz_first_quiz_date'), isFalse);
      expect(preferences.containsKey('quiz_daily_quiz_date'), isFalse);
      expect(preferences.containsKey('quiz_daily_quiz_count'), isFalse);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'elimina un repaso pendiente después de responderlo correctamente',
    setUp: () {
      when(
        () => reviewService.getWrongMasteryKeys(),
      ).thenAnswer(
        (_) async => {'compound:water:curated_formula'},
      );
      when(
        () => progressRepository.dueMasteryKeys(),
      ).thenAnswer((_) async => <String>{});
      when(
        () => curatedRepository.getAll(),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
      when(
        () => reviewService.removeMany(any()),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(ReviewQuizStarted());
      await bloc.stream.firstWhere((state) => state is QuizInProgress);

      final state = bloc.state as QuizInProgress;
      bloc.add(AnswerSelected(state.current.correctIndex));
      await bloc.stream.firstWhere(
        (next) => next is QuizInProgress && next.selected != null,
      );
      bloc.add(QuizFinished());
      bloc.add(QuizFinished());
    },
    skip: 2,
    expect: () => [
      isA<QuizCompleted>()
          .having((state) => state.score, 'puntaje', 1)
          .having((state) => state.total, 'total', 1),
    ],
    verify: (_) {
      final captured = verify(
        () => reviewService.removeMany(captureAny()),
      ).captured.single as Set<String>;

      expect(captured, {'compound:water:curated_formula'});
      verify(() => progressBloc.add(any())).called(1);
    },
  );

  blocTest<QuizBloc, QuizState>(
    'conserva un repaso pendiente después de responderlo incorrectamente',
    setUp: () {
      when(
        () => reviewService.getWrongMasteryKeys(),
      ).thenAnswer(
        (_) async => {'compound:water:curated_formula'},
      );
      when(
        () => progressRepository.dueMasteryKeys(),
      ).thenAnswer((_) async => <String>{});
      when(
        () => curatedRepository.getAll(),
      ).thenAnswer((_) async => [_curatedCompoundQuestion]);
      when(
        () => reviewService.addWrongQuestion(any(), any()),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(ReviewQuizStarted());
      await bloc.stream.firstWhere((state) => state is QuizInProgress);

      final state = bloc.state as QuizInProgress;
      bloc.add(AnswerSelected((state.current.correctIndex + 1) % 4));
      await bloc.stream.firstWhere(
        (next) => next is QuizInProgress && next.selected != null,
      );
      bloc.add(QuizFinished());
    },
    skip: 2,
    expect: () => [
      isA<QuizCompleted>()
          .having((state) => state.score, 'puntaje', 0)
          .having((state) => state.total, 'total', 1),
    ],
    verify: (_) {
      verifyNever(() => reviewService.removeMany(any()));
      verify(
        () => reviewService.addWrongQuestion(any(), any()),
      ).called(1);
    },
  );

  test('Quiz rápido descarta usos de neptunio pendientes y termina corto',
      () async {
    when(() => elementsRepository.getAll())
        .thenAnswer((_) async => _quickQuizElements);
    when(() => compoundsRepository.getAll()).thenAnswer((_) async => []);
    when(() => curatedRepository.getAll()).thenAnswer((_) async => [
          _curatedNeptuniumUseQuestion,
          _curatedIntroHydrogenQuestion,
        ]);
    when(() => reviewService.getWrongMasteryKeys())
        .thenAnswer((_) async => {'element:Np:element_use'});
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(QuizStarted(mode: QuizMode.mixed));
    final state = await bloc.stream.firstWhere(
      (state) => state is QuizInProgress,
    ) as QuizInProgress;

    expect(state.questions, hasLength(9));
    expect(
        state.questions
            .any((question) => question.questionId == 'curated-intro-hydrogen'),
        isTrue);
    expect(state.questions.any((question) => question.source == 'generated'),
        isTrue);
    expect(
        state.questions.every((question) => question.itemId != 'Np'), isTrue);
    expect(
        state.questions
            .every((question) => question.resolvedDifficulty == 'basic'),
        isTrue);
  });

  test('el uso pendiente de neptunio sigue disponible en Repaso de hoy',
      () async {
    when(() => elementsRepository.getAll())
        .thenAnswer((_) async => _quickQuizElements);
    when(() => compoundsRepository.getAll()).thenAnswer((_) async => []);
    when(() => curatedRepository.getAll())
        .thenAnswer((_) async => [_curatedNeptuniumUseQuestion]);
    when(() => reviewService.getWrongMasteryKeys())
        .thenAnswer((_) async => {'element:Np:element_use'});
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(ReviewQuizStarted());
    final state = await bloc.stream.firstWhere(
      (state) => state is QuizInProgress,
    ) as QuizInProgress;

    expect(
        state.questions.any((question) =>
            question.itemId == 'Np' && question.questionType == 'element_use'),
        isTrue);
    expect(
        state.questions
            .any((question) => question.questionId == 'curated-neptunium-use'),
        isTrue);
  });

  test('la práctica desde una ficha mixed conserva neptunio', () async {
    when(() => elementsRepository.getAll())
        .thenAnswer((_) async => _quickQuizElements);
    when(() => compoundsRepository.getAll()).thenAnswer((_) async => []);
    when(() => curatedRepository.getAll()).thenAnswer((_) async => []);
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(QuizStarted(mode: QuizMode.mixed, targetElementId: 'Np'));
    final state = await bloc.stream.firstWhere(
      (state) => state is QuizInProgress,
    ) as QuizInProgress;

    expect(state.questions, isNotEmpty);
    expect(
        state.questions.every((question) => question.itemId == 'Np'), isTrue);
    expect(
        state.questions
            .any((question) => question.questionType == 'element_use'),
        isTrue);
  });
}

final _curatedCompoundQuestion = CuratedQuestion.fromJson({
  'id': 'curated-water-formula',
  'module': 'compounds',
  'difficulty': 'basic',
  'itemType': 'compound',
  'itemIds': ['water'],
  'questionType': 'curated_formula',
  'prompt': '¿Cuál es la fórmula del agua?',
  'options': ['CO2', 'H2O', 'NaCl', 'NH3'],
  'correctIndex': 1,
  'explanation': 'El agua está formada por dos hidrógenos y un oxígeno.',
  'tags': ['compuestos'],
  'enabled': true,
});

final _curatedNeptuniumUseQuestion = CuratedQuestion.fromJson({
  'id': 'curated-neptunium-use',
  'module': 'elementsBasics',
  'difficulty': 'intermediate',
  'itemType': 'element',
  'itemIds': ['Np'],
  'questionType': 'curated_element_use',
  'prompt': '¿Qué uso tiene el neptunio?',
  'options': [
    'Detectores de neutrones',
    'Vidrio',
    'Globos',
    'Cables eléctricos',
  ],
  'correctIndex': 0,
  'explanation': 'Se usa en detectores de neutrones.',
  'learningObjectives': ['element:Np:element_use'],
  'tags': ['usos'],
  'enabled': true,
});

final _curatedIntroHydrogenQuestion = CuratedQuestion.fromJson({
  'id': 'curated-intro-hydrogen',
  'module': 'elementsBasics',
  'difficulty': 'basic',
  'itemType': 'element',
  'itemIds': ['H'],
  'questionType': 'curated_atomic_number',
  'prompt': 'Identifica el elemento con número atómico 1.',
  'options': ['Hidrógeno', 'Helio'],
  'correctIndex': 0,
  'explanation': 'Hidrógeno tiene número atómico 1.',
  'tags': ['número atómico'],
  'enabled': true,
});

const _fallbackQuestion = Question(
  itemId: 'fallback',
  itemType: 'compound',
  questionType: 'fallback',
  prompt: 'Pregunta de respaldo',
  options: ['A', 'B', 'C', 'D'],
  correctIndex: 0,
  explanation: 'Explicación de respaldo.',
);

String _dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

const _elements = <ElementItem>[
  ElementItem(
    id: 'H',
    name: 'Hidrógeno',
    symbol: 'H',
    atomicNumber: 1,
    category: 'No metal',
    summary: '',
    uses: [],
    funFact: '',
    x: 1,
    y: 1,
  ),
];

const _quickQuizElements = <ElementItem>[
  ..._elements,
  ElementItem(
    id: 'He',
    name: 'Helio',
    symbol: 'He',
    atomicNumber: 2,
    category: 'Gas noble',
    summary: '',
    uses: [],
    funFact: '',
    x: 18,
    y: 1,
  ),
  ElementItem(
    id: 'Np',
    name: 'Neptunio',
    symbol: 'Np',
    atomicNumber: 93,
    category: 'Actínido',
    summary: '',
    uses: ['Detectores de neutrones'],
    funFact: '',
    x: 7,
    y: 9,
  ),
];

const _compounds = <CompoundItem>[
  CompoundItem(
    id: 'water',
    name: 'Agua',
    formula: 'H2O',
    family: 'Óxido',
    molarMass: MolarMass(value: 18.015, unit: 'g/mol'),
    state: 'Líquido',
    summary: '',
    uses: [],
    safety: SafetyInfo(level: 'low', description: ''),
  ),
  CompoundItem(
    id: 'carbon-dioxide',
    name: 'Dióxido de carbono',
    formula: 'CO2',
    family: 'Óxido',
    molarMass: MolarMass(value: 44.01, unit: 'g/mol'),
    state: 'Gas',
    summary: '',
    uses: [],
    safety: SafetyInfo(level: 'low', description: ''),
  ),
  CompoundItem(
    id: 'sodium-chloride',
    name: 'Cloruro de sodio',
    formula: 'NaCl',
    family: 'Sal',
    molarMass: MolarMass(value: 58.44, unit: 'g/mol'),
    state: 'Sólido',
    summary: '',
    uses: [],
    safety: SafetyInfo(level: 'low', description: ''),
  ),
  CompoundItem(
    id: 'ammonia',
    name: 'Amoníaco',
    formula: 'NH3',
    family: 'Base',
    molarMass: MolarMass(value: 17.031, unit: 'g/mol'),
    state: 'Gas',
    summary: '',
    uses: [],
    safety: SafetyInfo(level: 'low', description: ''),
  ),
];
