import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../progress/data/progress_repository.dart';
import '../bloc/quiz_bloc.dart';
import '../bloc/quiz_event.dart';
import '../data/review_preview_service.dart';
import '../data/review_service.dart';
import '../domain/review_preview.dart';
import 'quiz_page.dart';
import 'review_preview_view.dart';

class QuizReviewPage extends StatefulWidget {
  const QuizReviewPage({super.key});

  @override
  State<QuizReviewPage> createState() => _QuizReviewPageState();
}

class _QuizReviewPageState extends State<QuizReviewPage> {
  late Future<ReviewPreview> _preview;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  void _loadPreview() {
    _preview = ReviewPreviewService(
      reviewService: context.read<ReviewService>(),
      progressRepository: context.read<ProgressRepository>(),
    ).load();
  }

  void _retry() => setState(_loadPreview);

  void _start(ReviewPreview preview) {
    context.read<QuizBloc>().add(
          ReviewQuizStarted(
            targetMasteryKeys: preview.masteryKeys,
            prioritizedMasteryKeys: preview.prioritizedMasteryKeys,
          ),
        );
    setState(() => _started = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_started) return const QuizPage(isReviewMode: true);

    return Scaffold(
      appBar: AppBar(title: const Text('Repaso personalizado')),
      body: FutureBuilder<ReviewPreview>(
        future: _preview,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ReviewPreviewErrorView(
              onRetry: _retry,
              onBack: () => context.go('/learn'),
            );
          }

          final preview = snapshot.data!;
          return ReviewPreviewView(
            preview: preview,
            onStart: () => _start(preview),
            onBack: () => context.go('/learn'),
          );
        },
      ),
    );
  }
}
