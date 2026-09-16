import 'package:chemix/features/compounds/data/compounds_repository.dart';
import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/progress/domain/quiz_topic_labels.dart';
import 'package:chemix/features/quiz/data/curated_question_repository.dart';
import 'package:chemix/features/quiz/data/curated_question_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('todos los itemIds editoriales existen en los catálogos', () async {
    final questions = await CuratedQuestionRepository().getAll(
      includeDisabled: true,
    );
    final elements = await ElementsRepository().getAll();
    final compounds = await CompoundsRepository().getAll();

    final errors = CuratedQuestionValidator.validateReferences(
      questions,
      elementIds: elements.map((element) => element.id).toSet(),
      compoundIds: compounds.map((compound) => compound.id).toSet(),
    );

    expect(errors, isEmpty, reason: errors.join('\n'));
  });

  test('todos los tipos editoriales tienen una etiqueta de progreso', () async {
    final questions = await CuratedQuestionRepository().getAll(
      includeDisabled: true,
    );
    final unknownKeys = questions
        .map((question) => '${question.itemType}:${question.questionType}')
        .where((key) => !QuizTopicLabels.isKnown(key))
        .toSet();

    expect(unknownKeys, isEmpty, reason: unknownKeys.join('\n'));
  });
}
