import 'dart:convert';

import 'package:flutter/services.dart';

import 'compound_item.dart';

export 'compound_item.dart';

class CompoundsRepository {
  List<CompoundItem>? _cache;

  Future<List<CompoundItem>> getAll() async {
    if (_cache != null) return _cache!;

    final raw = await rootBundle.loadString('assets/compounds.json');
    final decoded = jsonDecode(raw) as List<dynamic>;

    _cache = decoded
        .map((e) => CompoundItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return _cache!;
  }

  Future<CompoundItem?> getById(String id) async {
    final all = await getAll();
    try {
      return all.firstWhere((compound) => compound.id == id);
    } catch (_) {
      return null;
    }
  }
}
