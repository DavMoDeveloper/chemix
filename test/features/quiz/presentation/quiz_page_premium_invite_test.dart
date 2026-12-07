import 'dart:async';

import 'package:chemix/features/quiz/bloc/quiz_bloc.dart';
import 'package:chemix/features/quiz/bloc/quiz_event.dart';
import 'package:chemix/features/quiz/bloc/quiz_state.dart';
import 'package:chemix/features/quiz/domain/question.dart';
import 'package:chemix/features/quiz/presentation/quiz_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockQuizBloc extends Mock implements QuizBloc {}

void main() {
  setUpAll(() => registerFallbackValue(NextQuestion()));

  for (final isReviewMode in [false, true]) {
    testWidgets(
      'una respuesta incorrecta no tapa la explicación en '
      '${isReviewMode ? 'repaso' : 'quiz normal'}',
      (tester) async {
        tester.view.physicalSize = const Size(360, 540);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final bloc = _MockQuizBloc();
        final states = StreamController<QuizState>.broadcast();
        addTearDown(states.close);
        const explanation =
            'La explicación completa permite revisar el concepto antes de avanzar. '
            'Puedes desplazarte para leer todos los detalles de la respuesta.';
        const question = Question(
          itemId: 'sample',
          itemType: 'practice',
          questionType: 'concept',
          prompt: '¿Cuál es la respuesta correcta?',
          options: ['Correcta', 'Incorrecta'],
          correctIndex: 0,
          explanation: explanation,
        );
        QuizState current = QuizInProgress(
          index: 0,
          questions: [question],
          correctCount: 0,
          wrongCount: 2,
        );
        when(() => bloc.state).thenAnswer((_) => current);
        when(() => bloc.stream).thenAnswer((_) => states.stream);

        await tester.pumpWidget(
          BlocProvider<QuizBloc>.value(
            value: bloc,
            child: MaterialApp(
              home: QuizPage(isReviewMode: isReviewMode),
            ),
          ),
        );
        current = QuizInProgress(
          index: 0,
          questions: [question],
          correctCount: 0,
          selected: 1,
          wrongCount: 3,
        );
        states.add(current);
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text(explanation), findsOneWidget);
        await tester.ensureVisible(find.text(explanation));
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Continuar'));
        verify(() => bloc.add(any(that: isA<NextQuestion>()))).called(1);
      },
    );
  }
}
