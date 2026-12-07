import 'package:go_router/go_router.dart';

import '../core/analytics/analytics_service.dart';
import '../features/compounds/presentation/compound_detail_page.dart';
import '../features/elements/presentation/element_detail_page.dart';
import '../features/elements/presentation/home_page.dart';
import '../features/premium/presentation/paywall_page.dart';
import '../features/quiz/domain/quiz_generator.dart';
import '../features/quiz/presentation/learning_routes_page.dart';
import '../features/quiz/presentation/quiz_page.dart';
import '../features/quiz/presentation/quiz_result_page.dart';
import '../features/quiz/presentation/quiz_review_page.dart';

GoRouter buildRouter({required AnalyticsService analytics}) {
  return GoRouter(
    initialLocation: '/',
    observers: [analytics.navObserver],
    routes: [
      GoRoute(
        name: 'home',
        path: '/',
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            name: 'element_detail',
            path: 'element/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ElementDetailPage(elementId: id);
            },
          ),
          GoRoute(
            name: 'compound_detail',
            path: 'compound/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return CompoundDetailPage(compoundId: id);
            },
          ),
          GoRoute(
            name: 'learn',
            path: 'learn',
            builder: (context, state) => const LearningRoutesPage(),
          ),
          GoRoute(
            name: 'quiz',
            path: 'quiz',
            builder: (context, state) {
              final mode = quizModeFromName(state.uri.queryParameters['mode']);
              final targetElementId = state.uri.queryParameters['elementId'];
              return QuizPage(
                mode: mode,
                targetElementId: targetElementId,
              );
            },
          ),
          GoRoute(
            name: 'quiz_result',
            path: 'quiz/result',
            builder: (context, state) {
              final extra = state.extra as Map?;
              final score = extra?['score'] as int? ?? 0;
              final total = extra?['total'] as int? ?? 10;
              final mode = quizModeFromName(extra?['mode'] as String?);
              final reinforcedTopics = _stringList(
                extra?['reinforcedTopics'],
              );
              final pendingTopics = _stringList(
                extra?['pendingTopics'],
              );
              final targetElementId = extra?['targetElementId'] as String?;
              return QuizResultPage(
                score: score,
                total: total,
                showPremiumInvite: extra?['showPremiumInvite'] == true,
                mode: mode,
                reinforcedTopics: reinforcedTopics,
                pendingTopics: pendingTopics,
                targetElementId: targetElementId,
              );
            },
          ),
          GoRoute(
            name: 'premium',
            path: 'premium',
            builder: (context, state) => const PaywallPage(),
          ),
          GoRoute(
            name: 'quiz_review',
            path: 'quiz/review',
            builder: (context, state) => const QuizReviewPage(),
          ),
        ],
      ),
    ],
  );
}

List<String> _stringList(Object? value) {
  if (value is! Iterable) return const [];
  return value.whereType<String>().toList(growable: false);
}
