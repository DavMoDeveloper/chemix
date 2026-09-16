import 'package:chemix/features/quiz/data/curated_question.dart';
import 'package:chemix/features/quiz/data/curated_question_quality_auditor.dart';
import 'package:chemix/features/quiz/data/curated_question_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el banco editorial real supera la auditoría de calidad', () async {
    final questions = await CuratedQuestionRepository().getAll(
      includeDisabled: true,
    );

    final issues = CuratedQuestionQualityAuditor.audit(questions);

    expect(issues, isEmpty, reason: issues.join('\n'));
  }, tags: 'editorial-audit');

  test('detecta explicaciones cortas y opciones débiles', () {
    final question = _question(
      id: 'weak-question',
      explanation: 'Porque sí.',
      options: ['Na', 'K', 'Li', 'Ninguna de las anteriores'],
    );

    final issues = CuratedQuestionQualityAuditor.audit([question]);
    final codes = issues.map((issue) => issue.code);

    expect(codes, contains('short_explanation'));
    expect(codes, contains('weak_option'));
  });

  test('detecta enunciados casi duplicados', () {
    final first = _question(
      id: 'first',
      prompt: '¿Cuál es el símbolo químico del sodio?',
    );
    final second = _question(
      id: 'second',
      prompt: 'Cual es el simbolo quimico del sodio',
    );

    final issues = CuratedQuestionQualityAuditor.audit([first, second]);

    expect(
      issues.where((issue) => issue.code == 'similar_prompts'),
      hasLength(1),
    );
  });

  test('detecta cobertura y dificultad insuficientes', () {
    final questions = [
      for (var index = 0; index < 5; index++) _question(id: 'basic-$index'),
      _question(id: 'advanced', difficulty: 'advanced'),
    ];

    final codes = CuratedQuestionQualityAuditor.audit(questions)
        .map((issue) => issue.code)
        .toSet();

    expect(codes, contains('insufficient_type_coverage'));
    expect(codes, contains('unbalanced_difficulty'));
    expect(codes, contains('insufficient_module_coverage'));
  });
}

CuratedQuestion _question({
  required String id,
  String prompt = '¿Qué elemento tiene número atómico 1?',
  String explanation =
      'El hidrógeno posee número atómico 1 y ocupa la primera posición de la tabla periódica.',
  List<String> options = const ['Hidrógeno', 'Helio', 'Litio', 'Oxígeno'],
  String difficulty = 'basic',
}) {
  return CuratedQuestion.fromJson({
    'id': id,
    'module': 'elementsBasics',
    'difficulty': difficulty,
    'itemType': 'element',
    'itemIds': ['H'],
    'questionType': 'curated_atomic_number',
    'prompt': prompt,
    'options': options,
    'correctIndex': 0,
    'explanation': explanation,
    'tags': ['elementos'],
    'enabled': true,
  });
}
