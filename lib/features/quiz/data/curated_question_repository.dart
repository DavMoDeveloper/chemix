import 'dart:convert';

import 'package:flutter/services.dart';

import 'curated_question.dart';
import 'curated_question_validator.dart';

class CuratedQuestionRepository {
  final AssetBundle _bundle;
  List<CuratedQuestion>? _cache;

  CuratedQuestionRepository({
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  Future<List<CuratedQuestion>> getAll({
    bool includeDisabled = false,
  }) async {
    final questions = await _load();

    if (includeDisabled) {
      return questions;
    }

    return List.unmodifiable(
      questions.where((question) => question.enabled),
    );
  }

  Future<List<CuratedQuestion>> getForModule(
    String module, {
    String? difficulty,
  }) async {
    final questions = await getAll();

    return List.unmodifiable(
      questions.where(
        (question) =>
            question.module == module &&
            (difficulty == null || question.difficulty == difficulty),
      ),
    );
  }

  Future<CuratedQuestion?> getById(String id) async {
    final questions = await _load();

    for (final question in questions) {
      if (question.id == id) {
        return question;
      }
    }

    return null;
  }

  Future<List<CuratedQuestion>> _load() async {
    if (_cache != null) {
      return _cache!;
    }

    final raw = await _bundle.loadString(
      'assets/questions.json',
    );

    _cache = decode(raw);
    return _cache!;
  }

  static List<CuratedQuestion> decode(String raw) {
    final Object? decoded;

    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error) {
      throw FormatException(
        'questions.json no contiene JSON válido: ${error.message}',
      );
    }

    if (decoded is! List) {
      throw const FormatException(
        'questions.json debe contener una lista de preguntas.',
      );
    }

    final questions = <CuratedQuestion>[];

    for (var index = 0; index < decoded.length; index++) {
      final entry = decoded[index];

      if (entry is! Map<String, dynamic>) {
        throw FormatException(
          'La entrada $index de questions.json no es un objeto.',
        );
      }

      questions.add(
        CuratedQuestion.fromJson(entry),
      );
    }

    final errors = CuratedQuestionValidator.validateAll(
      questions,
    );

    if (errors.isNotEmpty) {
      throw FormatException(
        'El banco de preguntas contiene errores:\n'
        '${errors.join('\n')}',
      );
    }

    return List.unmodifiable(questions);
  }
}
