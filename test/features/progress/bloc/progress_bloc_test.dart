import 'dart:async';
import 'package:chemix/features/progress/bloc/progress_bloc.dart';
import 'package:chemix/features/progress/bloc/progress_event.dart';
import 'package:chemix/features/progress/bloc/progress_state.dart';
import 'package:chemix/features/progress/data/progress_repository.dart';
import 'package:chemix/features/progress/presentation/progress_page.dart';
import 'package:chemix/features/quiz/data/review_preview_service.dart';
import 'package:chemix/features/quiz/data/review_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class Repo extends Mock implements ProgressRepository {}

class Reviews extends Mock implements ReviewService {}

class RecordingProgressBloc extends ProgressBloc {
  RecordingProgressBloc({
    required super.repo,
    required super.reviewPreviewService,
  });

  final errors = <Object>[];

  @override
  void onError(Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(error, stackTrace);
  }
}

ProgressData data(int quizzes) => ProgressData(
    quizzesCompleted: quizzes,
    streak: 1,
    learnedPercent: quizzes / 118,
    masteryItems: const [],
    topics: const [],
    dueReviewCount: 0,
    masteredCount: 0);
ReviewMistake mistake(String id) => ReviewMistake(
    masteryKey: 'element:$id:symbol',
    itemId: id,
    itemType: 'element',
    questionType: 'symbol',
    prompt: '',
    selectedAnswer: '',
    correctAnswer: '',
    explanation: '',
    answeredAt: '',
    count: 1);
void main() {
  late Repo repo;
  late Reviews reviews;
  late RecordingProgressBloc bloc;
  setUp(() {
    repo = Repo();
    reviews = Reviews();
    when(() => repo.updateAfterQuiz(
        score: any(named: 'score'),
        total: any(named: 'total'),
        correctElementIds: any(named: 'correctElementIds'),
        answers: any(named: 'answers'))).thenAnswer((_) async {});
    bloc = RecordingProgressBloc(
        repo: repo,
        reviewPreviewService: ReviewPreviewService(
            reviewService: reviews, progressRepository: repo));
  });
  tearDown(() => bloc.close());
  test(
      'quiz completion publishes mistakes and statistics together without navigation',
      () async {
    when(() => repo.load()).thenAnswer((_) async => data(1));
    when(() => reviews.getMistakes()).thenAnswer((_) async =>
        [mistake('H'), mistake('He'), mistake('Li'), mistake('Be')]);
    final loaded = bloc.stream.firstWhere((s) => s is ProgressLoaded);
    bloc.add(ProgressUpdatedAfterQuiz(score: 0, total: 4));
    final state = await loaded as ProgressLoaded;
    expect(state.reviewPreview!.pendingCount, 4);
    expect(state.data.quizzesCompleted, 1);
    expect(state.data.streak, 1);
    expect(state.data.learnedPercent, 1 / 118);
  });
  test('review completion replaces pending mistakes immediately', () async {
    var mistakes = [mistake('H'), mistake('He')];
    when(() => reviews.getMistakes()).thenAnswer((_) async => mistakes);
    when(() => repo.load()).thenAnswer((_) async => data(1));
    var loaded = bloc.stream.firstWhere((s) => s is ProgressLoaded);
    bloc.add(ProgressStarted());
    expect((await loaded as ProgressLoaded).reviewPreview!.pendingCount, 2);
    mistakes = [
      mistake('He')
    ]; // QuizBloc has awaited removeMany before dispatch.
    loaded = bloc.stream.firstWhere((s) => s is ProgressLoaded);
    bloc.add(ProgressUpdatedAfterQuiz(score: 1, total: 1));
    expect((await loaded as ProgressLoaded).reviewPreview!.masteryKeys,
        {'element:He:symbol'});
  });
  test('older load cannot overwrite a newer load', () async {
    final old = Completer<ProgressData>();
    final entered = Completer<void>();
    var calls = 0;
    when(() => repo.load()).thenAnswer((_) {
      if (++calls == 1) {
        entered.complete();
        return old.future;
      }
      return Future.value(data(2));
    });
    when(() => reviews.getMistakes()).thenAnswer((_) async => []);
    final states = <ProgressState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(ProgressStarted());
    await entered.future;
    final fresh = bloc.stream.firstWhere((s) => s is ProgressLoaded);
    bloc.add(ProgressStarted());
    await fresh;
    old.complete(data(0));
    await bloc.close();
    await subscription.cancel();
    expect(
        states.whereType<ProgressLoaded>().map((s) => s.data.quizzesCompleted),
        [2]);
  });
  test('returning load waits for quiz consolidation', () async {
    final write = Completer<void>();
    final entered = Completer<void>();
    when(() => repo.updateAfterQuiz(
        score: any(named: 'score'),
        total: any(named: 'total'),
        correctElementIds: any(named: 'correctElementIds'),
        answers: any(named: 'answers'))).thenAnswer((_) {
      entered.complete();
      return write.future;
    });
    when(() => repo.load()).thenAnswer((_) async => data(3));
    when(() => reviews.getMistakes()).thenAnswer((_) async => []);
    bloc.add(ProgressUpdatedAfterQuiz(score: 1, total: 1));
    await entered.future;
    bloc.add(ProgressStarted());
    verifyNever(() => repo.load());
    final loaded = bloc.stream.firstWhere((s) => s is ProgressLoaded);
    write.complete();
    expect((await loaded as ProgressLoaded).data.quizzesCompleted, 3);
  });

  test('a failed save is reported and the next quiz updates Progress',
      () async {
    final failure = StateError('storage unavailable');
    var writes = 0;
    when(() => repo.updateAfterQuiz(
        score: any(named: 'score'),
        total: any(named: 'total'),
        correctElementIds: any(named: 'correctElementIds'),
        answers: any(named: 'answers'))).thenAnswer((_) async {
      if (++writes == 1) throw failure;
    });
    when(() => repo.load()).thenAnswer((_) async => data(writes));
    when(() => reviews.getMistakes()).thenAnswer((_) async => []);

    final failed = bloc.stream.firstWhere((state) => state is ProgressError);
    bloc.add(ProgressUpdatedAfterQuiz(score: 0, total: 1));
    final errorState = await failed as ProgressError;
    expect(errorState.message, contains('No se pudo guardar'));
    expect(bloc.errors, [same(failure)]);
    verifyNever(() => repo.load());

    final updated = bloc.stream.firstWhere((state) => state is ProgressLoaded);
    bloc.add(ProgressUpdatedAfterQuiz(score: 1, total: 1));
    expect((await updated as ProgressLoaded).data.quizzesCompleted, 2);
    expect(writes, 2);
    verify(() => repo.load()).called(1);
  });

  test('a queued quiz writes after an earlier write fails', () async {
    final firstWrite = Completer<void>();
    final entered = Completer<void>();
    final failure = StateError('storage unavailable');
    var writes = 0;
    when(() => repo.updateAfterQuiz(
        score: any(named: 'score'),
        total: any(named: 'total'),
        correctElementIds: any(named: 'correctElementIds'),
        answers: any(named: 'answers'))).thenAnswer((_) {
      if (++writes == 1) {
        entered.complete();
        return firstWrite.future;
      }
      return Future.value();
    });
    when(() => repo.load()).thenAnswer((_) async => data(writes));
    when(() => reviews.getMistakes()).thenAnswer((_) async => []);

    final failed = bloc.stream.firstWhere((state) => state is ProgressError);
    final updated = bloc.stream.firstWhere((state) => state is ProgressLoaded);
    bloc.add(ProgressUpdatedAfterQuiz(score: 0, total: 1));
    await entered.future;
    bloc.add(ProgressUpdatedAfterQuiz(score: 1, total: 1));
    expect(writes, 1);
    verifyNever(() => repo.load());

    firstWrite.completeError(failure);
    await failed;
    expect((await updated as ProgressLoaded).data.quizzesCompleted, 2);
    expect(writes, 2);
    expect(bloc.errors, [same(failure)]);
    verify(() => repo.load()).called(1);
  });

  testWidgets('opening Progress keeps a failed save visible', (tester) async {
    when(() => repo.updateAfterQuiz(
        score: any(named: 'score'),
        total: any(named: 'total'),
        correctElementIds: any(named: 'correctElementIds'),
        answers: any(named: 'answers'))).thenAnswer((_) async {
      throw StateError('storage unavailable');
    });

    await tester.runAsync(() async {
      final failed = bloc.stream.firstWhere((state) => state is ProgressError);
      bloc.add(ProgressUpdatedAfterQuiz(score: 0, total: 1));
      await failed;
    });
    await tester.pumpWidget(
      BlocProvider<ProgressBloc>.value(
        value: bloc,
        child: const MaterialApp(home: Scaffold(body: ProgressPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudo guardar'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    verifyNever(() => repo.load());
  });
}
