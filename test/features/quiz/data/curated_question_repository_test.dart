import 'dart:convert';

import 'package:chemix/features/quiz/data/curated_question_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CuratedQuestionRepository.decode', () {
    test('decodifica una lista válida', () {
      final raw = jsonEncode([
        _questionJson(
          id: 'question-01',
          module: 'elementsBasics',
        ),
        _questionJson(
          id: 'question-02',
          module: 'compounds',
        ),
      ]);

      final questions = CuratedQuestionRepository.decode(raw);

      expect(questions, hasLength(2));
      expect(questions.first.id, 'question-01');
      expect(questions.last.id, 'question-02');
    });

    test('rechaza JSON mal formado', () {
      expect(
        () => CuratedQuestionRepository.decode('{invalid'),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza una raíz que no sea una lista', () {
      final raw = jsonEncode({
        'questions': [],
      });

      expect(
        () => CuratedQuestionRepository.decode(raw),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('debe contener una lista'),
          ),
        ),
      );
    });

    test('rechaza preguntas que no sean objetos', () {
      final raw = jsonEncode([
        _questionJson(id: 'question-01'),
        'entrada inválida',
      ]);

      expect(
        () => CuratedQuestionRepository.decode(raw),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('no es un objeto'),
          ),
        ),
      );
    });

    test('rechaza preguntas con errores de validación', () {
      final invalidQuestion = _questionJson(
        id: 'question-01',
      );

      invalidQuestion['options'] = ['Na', 'Na'];
      invalidQuestion['correctIndex'] = 10;

      expect(
        () => CuratedQuestionRepository.decode(
          jsonEncode([invalidQuestion]),
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('contiene errores'),
          ),
        ),
      );
    });
  });

  group('CuratedQuestionRepository', () {
    test('carga las seis preguntas del asset real', () async {
      final repository = CuratedQuestionRepository();

      final questions = await repository.getAll();

      expect(questions, hasLength(6));
      expect(
        questions.map((question) => question.id).toSet(),
        hasLength(6),
      );
    });

    test('filtra las preguntas por módulo', () async {
      final repository = CuratedQuestionRepository();

      final basics = await repository.getForModule(
        'elementsBasics',
      );
      final categories = await repository.getForModule(
        'elementCategories',
      );
      final compounds = await repository.getForModule(
        'compounds',
      );

      expect(basics, hasLength(2));
      expect(categories, hasLength(2));
      expect(compounds, hasLength(2));
    });

    test('filtra por módulo y dificultad', () async {
      final repository = CuratedQuestionRepository();

      final questions = await repository.getForModule(
        'elementCategories',
        difficulty: 'intermediate',
      );

      expect(questions, hasLength(1));
      expect(questions.single.id, 'category-helium-neon-01');
    });

    test('busca una pregunta por id', () async {
      final repository = CuratedQuestionRepository();

      final question = await repository.getById(
        'element-sodium-symbol-01',
      );
      final missing = await repository.getById(
        'does-not-exist',
      );

      expect(question, isNotNull);
      expect(question!.correctAnswer, 'Na');
      expect(missing, isNull);
    });

    test('excluye deshabilitadas y utiliza el caché', () async {
      final bundle = _StringAssetBundle(
        jsonEncode([
          _questionJson(
            id: 'enabled-question',
            enabled: true,
          ),
          _questionJson(
            id: 'disabled-question',
            enabled: false,
          ),
        ]),
      );

      final repository = CuratedQuestionRepository(
        bundle: bundle,
      );

      final enabled = await repository.getAll();
      final all = await repository.getAll(
        includeDisabled: true,
      );

      expect(enabled, hasLength(1));
      expect(enabled.single.id, 'enabled-question');
      expect(all, hasLength(2));
      expect(bundle.loadCount, 1);
    });
  });
}

Map<String, dynamic> _questionJson({
  required String id,
  String module = 'elementsBasics',
  bool enabled = true,
}) {
  return {
    'id': id,
    'module': module,
    'difficulty': 'basic',
    'itemType': 'element',
    'itemIds': ['Na'],
    'questionType': 'curated_symbol',
    'prompt': '¿Cuál es el símbolo químico del sodio?',
    'options': ['So', 'S', 'Na', 'Sd'],
    'correctIndex': 2,
    'explanation': 'El símbolo del sodio es Na.',
    'tags': ['elementos'],
    'enabled': enabled,
  };
}

class _StringAssetBundle extends CachingAssetBundle {
  final String content;
  int loadCount = 0;

  _StringAssetBundle(this.content);

  @override
  Future<ByteData> load(String key) async {
    loadCount++;

    final bytes = Uint8List.fromList(
      utf8.encode(content),
    );

    return ByteData.sublistView(bytes);
  }
}
