import 'package:equatable/equatable.dart';
import '../../quiz/domain/review_preview.dart';
import '../data/progress_repository.dart';

sealed class ProgressState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProgressLoading extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final ProgressData data;
  final ReviewPreview? reviewPreview;
  ProgressLoaded(this.data, {this.reviewPreview});

  @override
  List<Object?> get props => [data, reviewPreview];
}
