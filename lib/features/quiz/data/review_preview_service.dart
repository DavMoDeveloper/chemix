import '../../progress/data/progress_repository.dart';
import '../domain/review_preview.dart';
import 'review_priority_service.dart';
import 'review_service.dart';

class ReviewPreviewService {
  final ReviewService reviewService;
  final ProgressRepository progressRepository;

  const ReviewPreviewService({
    required this.reviewService,
    required this.progressRepository,
  });

  Future<ReviewPreview> load({ProgressData? progress}) async {
    final mistakes = await reviewService.getMistakes();
    progress ??= await progressRepository.load();
    final keys = {
      ...mistakes.map((mistake) => mistake.masteryKey),
      ...progress.dueMasteryKeys,
    };
    final prioritized = ReviewPriorityService.prioritize(
      masteryKeys: keys,
      mistakes: mistakes,
      masteryItems: progress.masteryItems,
    );
    return ReviewPreview.fromMasteryKeys(prioritized);
  }
}
