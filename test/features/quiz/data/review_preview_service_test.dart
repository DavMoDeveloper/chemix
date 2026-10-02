import 'package:chemix/features/progress/data/progress_repository.dart';
import 'package:chemix/features/quiz/data/review_preview_service.dart';
import 'package:chemix/features/quiz/data/review_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockProgressRepository extends Mock implements ProgressRepository {}

class _MockReviewService extends Mock implements ReviewService {}

void main() {
  late _MockProgressRepository progressRepository;
  late _MockReviewService reviewService;

  setUp(() {
    progressRepository = _MockProgressRepository();
    reviewService = _MockReviewService();
  });

  test('incluye un error aunque su próximo repaso esté en el futuro', () async {
    final item = _item(nextReviewAt: '2100-01-01T00:00:00.000');
    final mistake = _mistake(item.key);
    final progress = _progress([item]);
    when(() => reviewService.getMistakes()).thenAnswer((_) async => [mistake]);
    when(() => progressRepository.load()).thenAnswer((_) async => progress);

    final preview = await ReviewPreviewService(
      reviewService: reviewService,
      progressRepository: progressRepository,
    ).load();

    expect(preview.masteryKeys, {item.key});
    expect(preview.pendingCount, 1);
    verify(() => reviewService.getMistakes()).called(1);
    verify(() => progressRepository.load()).called(1);
    verifyNoMoreInteractions(reviewService);
    verifyNoMoreInteractions(progressRepository);
  });

  test('queda vacío sin errores ni repasos vencidos', () async {
    final item = _item(nextReviewAt: '2100-01-01T00:00:00.000');
    when(() => reviewService.getMistakes()).thenAnswer((_) async => const []);
    when(() => progressRepository.load())
        .thenAnswer((_) async => _progress([item]));

    final preview = await ReviewPreviewService(
      reviewService: reviewService,
      progressRepository: progressRepository,
    ).load();

    expect(preview.isEmpty, isTrue);
  });
}

MasteryItem _item({required String nextReviewAt}) {
  return MasteryItem(
    key: 'compound:water:formula',
    itemId: 'water',
    itemType: 'compound',
    questionType: 'formula',
    topic: 'compound:formula',
    correctCount: 1,
    wrongCount: 1,
    lastAnsweredAt: '2026-09-20T00:00:00.000',
    nextReviewAt: nextReviewAt,
    mastery: 0.5,
  );
}

ReviewMistake _mistake(String key) {
  return ReviewMistake(
    masteryKey: key,
    itemId: 'water',
    itemType: 'compound',
    questionType: 'formula',
    prompt: '¿Cuál es la fórmula del agua?',
    selectedAnswer: 'CO2',
    correctAnswer: 'H2O',
    explanation: 'El agua es H2O.',
    answeredAt: '2026-09-20T00:00:00.000',
    count: 1,
  );
}

ProgressData _progress(List<MasteryItem> items) {
  return ProgressData(
    quizzesCompleted: 1,
    streak: 1,
    learnedPercent: 0,
    masteryItems: items,
    topics: const [],
    dueReviewCount: items.where((item) => item.isDue).length,
    masteredCount: 0,
  );
}
