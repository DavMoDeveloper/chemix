import 'package:chemix/features/quiz/data/curated_question.dart';
import 'package:chemix/features/quiz/data/curated_question_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CuratedQuestion', () {
    test('convierte correctamente un JSON válido', () {
      final question = CuratedQuestion.fromJson(
        _validQuestionJson(),
      );

      expect(question.id, 'element-sodium-symbol-01');
      expect(question.module, 'elementsBasics');
      expect(question.difficulty, 'basic');
      expect(question.itemType, 'element');
      expect(question.itemIds, ['Na']);
      expect(question.questionType, 'curated_symbol');
      expect(question.options, hasLength(4));
      expect(question.correctIndex, 2);
      expect(question.correctAnswer, 'Na');
      expect(question.primaryItemId, 'Na');
      expect(question.enabled, isTrue);
      expect(question.imageAsset, isNull);
    });

    test('limpia espacios en textos y listas', () {
      final json = _validQuestionJson();
      json['id'] = '  question-01  ';
      json['itemIds'] = [' Na '];
      json['options'] = [' So ', ' S ', ' Na ', ' Sd '];

      final question = CuratedQuestion.fromJson(json);

      expect(question.id, 'question-01');
      expect(question.itemIds, ['Na']);
      expect(question.options, ['So', 'S', 'Na', 'Sd']);
    });

    test('usa valores seguros cuando faltan campos', () {
      final question = CuratedQuestion.fromJson(const {});

      expect(question.id, isEmpty);
      expect(question.itemIds, isEmpty);
      expect(question.options, isEmpty);
      expect(question.correctIndex, -1);
      expect(question.correctAnswer, isEmpty);
      expect(question.enabled, isTrue);
      expect(question.imageAsset, isNull);
    });

    test('convierte una pregunta editorial al modelo del quiz', () {
      final curated = CuratedQuestion.fromJson(
        _validQuestionJson(),
      );

      final question = curated.toQuestion();

      expect(question.questionId, curated.id);
      expect(question.stableId, curated.id);
      expect(question.itemId, 'Na');
      expect(question.itemIds, ['Na']);
      expect(question.allItemIds, ['Na']);
      expect(question.itemType, 'element');
      expect(question.questionType, 'curated_symbol');
      expect(question.correctAnswer, 'Na');
      expect(question.source, 'curated');
      expect(question.difficulty, 'basic');
      expect(question.imageAsset, isNull);
    });

    test('conserva varios itemIds al convertir una pregunta', () {
      final json = _validQuestionJson();
      json['id'] = 'shared-category-01';
      json['itemIds'] = ['He', 'Ne'];
      json['questionType'] = 'curated_shared_category';

      final curated = CuratedQuestion.fromJson(json);
      final question = curated.toQuestion();

      expect(question.itemId, 'He');
      expect(question.itemIds, ['He', 'Ne']);
      expect(question.allItemIds, ['He', 'Ne']);
      expect(
        question.masteryKeys,
        [
          'element:He:curated_shared_category',
          'element:Ne:curated_shared_category',
        ],
      );
    });

    test('convierte preguntas conceptuales sin tratarlas como compuestos', () {
      final json = _validQuestionJson();
      json['id'] = 'safety-ghs-oxidizer-01';
      json['itemType'] = 'concept';
      json['itemIds'] = ['ghs-oxidizer'];
      json['questionType'] = 'safety_pictogram';

      final curated = CuratedQuestion.fromJson(json);
      final question = curated.toQuestion();

      expect(question.itemType, 'concept');
      expect(question.itemId, 'ghs-oxidizer');
      expect(question.source, 'curated');
    });
  });

  group('CuratedQuestionValidator', () {
    test('acepta una pregunta válida', () {
      final question = CuratedQuestion.fromJson(
        _validQuestionJson(),
      );

      final errors = CuratedQuestionValidator.validate(question);

      expect(errors, isEmpty);
    });

    test('detecta opciones duplicadas ignorando mayúsculas y espacios', () {
      final json = _validQuestionJson();
      json['options'] = ['Na', ' na ', 'S', 'Sd'];

      final question = CuratedQuestion.fromJson(json);
      final errors = CuratedQuestionValidator.validate(question);

      expect(errors, contains('Las opciones deben ser únicas.'));
    });

    test('detecta una cantidad incorrecta de opciones', () {
      final json = _validQuestionJson();
      json['options'] = ['Na', 'S', 'K'];

      final question = CuratedQuestion.fromJson(json);
      final errors = CuratedQuestionValidator.validate(question);

      expect(
        errors,
        contains(
          'La pregunta debe tener exactamente cuatro opciones.',
        ),
      );
    });

    test('detecta un índice correcto fuera de rango', () {
      final json = _validQuestionJson();
      json['correctIndex'] = 10;

      final question = CuratedQuestion.fromJson(json);
      final errors = CuratedQuestionValidator.validate(question);

      expect(
        errors,
        contains('correctIndex está fuera del rango de opciones.'),
      );
    });

    test('detecta módulos, dificultades y tipos desconocidos', () {
      final json = _validQuestionJson();
      json['module'] = 'unknown';
      json['difficulty'] = 'expert';
      json['itemType'] = 'unknown';

      final question = CuratedQuestion.fromJson(json);
      final errors = CuratedQuestionValidator.validate(question);

      expect(errors, contains('Módulo desconocido: "unknown".'));
      expect(errors, contains('Dificultad desconocida: "expert".'));
      expect(
        errors,
        contains('Tipo de elemento desconocido: "unknown".'),
      );
    });

    test('detecta identificadores duplicados en el banco', () {
      final first = CuratedQuestion.fromJson(
        _validQuestionJson(),
      );
      final second = CuratedQuestion.fromJson(
        _validQuestionJson(),
      );

      final errors = CuratedQuestionValidator.validateAll(
        [first, second],
      );

      expect(
        errors,
        contains(
          'element-sodium-symbol-01: el id está duplicado.',
        ),
      );
    });

    test('rechaza imágenes fuera de assets', () {
      final json = _validQuestionJson();
      json['imageAsset'] = 'images/pictogram.png';

      final question = CuratedQuestion.fromJson(json);
      final errors = CuratedQuestionValidator.validate(question);

      expect(
        errors,
        contains('imageAsset debe ser una ruta dentro de assets.'),
      );
    });

    test('detecta referencias desconocidas de elementos y compuestos', () {
      final elementJson = _validQuestionJson();
      elementJson['id'] = 'invalid-element-reference';
      elementJson['itemIds'] = ['Xx'];

      final compoundJson = _validQuestionJson();
      compoundJson['id'] = 'invalid-compound-reference';
      compoundJson['itemType'] = 'compound';
      compoundJson['itemIds'] = ['unknown-compound'];

      final errors = CuratedQuestionValidator.validateReferences(
        [
          CuratedQuestion.fromJson(elementJson),
          CuratedQuestion.fromJson(compoundJson),
        ],
        elementIds: {'Na'},
        compoundIds: {'water'},
      );

      expect(
        errors,
        contains(
          'invalid-element-reference: itemId element desconocido: "Xx".',
        ),
      );
      expect(
        errors,
        contains(
          'invalid-compound-reference: itemId compound desconocido: '
          '"unknown-compound".',
        ),
      );
    });

    test('ignora referencias propias de preguntas conceptuales', () {
      final json = _validQuestionJson();
      json['id'] = 'safety-question';
      json['itemType'] = 'concept';
      json['itemIds'] = ['ghs-oxidizer'];

      final errors = CuratedQuestionValidator.validateReferences(
        [CuratedQuestion.fromJson(json)],
        elementIds: const {},
        compoundIds: const {},
      );

      expect(errors, isEmpty);
    });
  });
}

Map<String, dynamic> _validQuestionJson() {
  return {
    'id': 'element-sodium-symbol-01',
    'module': 'elementsBasics',
    'difficulty': 'basic',
    'itemType': 'element',
    'itemIds': ['Na'],
    'questionType': 'curated_symbol',
    'prompt': '¿Cuál es el símbolo químico del sodio?',
    'options': ['So', 'S', 'Na', 'Sd'],
    'correctIndex': 2,
    'explanation': 'El símbolo Na proviene del nombre latino Natrium.',
    'tags': ['elementos', 'símbolos'],
    'enabled': true,
  };
}
