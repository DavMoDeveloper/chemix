import '../../progress/data/progress_repository.dart';
import '../domain/review_preview.dart';
import 'review_service.dart';

class ReviewPreviewService {
  final ReviewService reviewService;
  final ProgressRepository progressRepository;

  const ReviewPreviewService({
    required this.reviewService,
    required this.progressRepository,
  });

  Future<ReviewPreview> load() async {
    final wrongKeys = await reviewService.getWrongMasteryKeys();
    final dueKeys = await progressRepository.dueMasteryKeys();
    return ReviewPreview.fromMasteryKeys({...wrongKeys, ...dueKeys});
  }
}
