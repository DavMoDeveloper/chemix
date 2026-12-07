import 'package:flutter_bloc/flutter_bloc.dart';
import '../../quiz/data/review_preview_service.dart';
import '../data/progress_repository.dart';
import 'progress_event.dart';
import 'progress_state.dart';

class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  final ProgressRepository repo;
  final ReviewPreviewService? reviewPreviewService;
  int _loadVersion = 0;
  Future<void> _pendingWrite = Future.value();

  ProgressBloc({required this.repo, this.reviewPreviewService})
      : super(ProgressLoading()) {
    on<ProgressStarted>(_onStarted);
    on<ProgressUpdatedAfterQuiz>(_onUpdatedAfterQuiz);
  }

  Future<void> _onStarted(
      ProgressStarted event, Emitter<ProgressState> emit) async {
    await _load(emit);
  }

  Future<void> _onUpdatedAfterQuiz(
      ProgressUpdatedAfterQuiz e, Emitter<ProgressState> emit) async {
    // Invalidate in-flight reads before writing and make navigation reads wait.
    ++_loadVersion;
    final previousWrite = _pendingWrite;
    final write =
        _pendingWrite = previousWrite.then((_) => repo.updateAfterQuiz(
              score: e.score,
              total: e.total,
              correctElementIds: e.correctElementIds,
              answers: e.answers,
            ));
    await write;
    await _load(emit);
  }

  Future<void> _load(Emitter<ProgressState> emit) async {
    final version = ++_loadVersion;
    await _pendingWrite;
    final data = await repo.load();
    final preview = await reviewPreviewService?.load(progress: data);
    if (version == _loadVersion && !emit.isDone) {
      emit(ProgressLoaded(data, reviewPreview: preview));
    }
  }
}
