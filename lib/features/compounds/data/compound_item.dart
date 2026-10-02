class CompositionEntry {
  final String element;
  final String symbol;
  final int count;

  const CompositionEntry({
    required this.element,
    required this.symbol,
    required this.count,
  });

  factory CompositionEntry.fromJson(Map<String, dynamic> json) {
    return CompositionEntry(
      element: (json['element'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'element': element,
        'symbol': symbol,
        'count': count,
      };
}

class MolarMass {
  final double value;
  final String unit;

  const MolarMass({required this.value, required this.unit});

  factory MolarMass.fromJson(Map<String, dynamic> json) {
    return MolarMass(
      value: (json['value'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] ?? 'g/mol').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'value': value, 'unit': unit};

  String get formatted {
    final number = value
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return '$number $unit';
  }
}

class CompoundProperties {
  final String color;
  final String odor;
  final String solubility;
  final List<String> physical;
  final List<String> chemical;

  const CompoundProperties({
    this.color = '',
    this.odor = '',
    this.solubility = '',
    this.physical = const [],
    this.chemical = const [],
  });

  factory CompoundProperties.fromJson(Map<String, dynamic> json) {
    return CompoundProperties(
      color: (json['color'] ?? '').toString(),
      odor: (json['odor'] ?? '').toString(),
      solubility: (json['solubility'] ?? '').toString(),
      physical: _stringList(json['physical']),
      chemical: _stringList(json['chemical']),
    );
  }

  Map<String, dynamic> toJson() => {
        'color': color,
        'odor': odor,
        'solubility': solubility,
        'physical': physical,
        'chemical': chemical,
      };
}

class SafetyInfo {
  final String level;
  final String description;

  const SafetyInfo({required this.level, required this.description});

  factory SafetyInfo.fromJson(Map<String, dynamic> json) {
    return SafetyInfo(
      level: (json['level'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'description': description,
      };
}

class QuizData {
  final bool enabled;
  final List<String> questionTypes;

  const QuizData({
    this.enabled = true,
    this.questionTypes = const [],
  });

  factory QuizData.fromJson(Map<String, dynamic> json) {
    return QuizData(
      enabled: json['enabled'] as bool? ?? true,
      questionTypes: _stringList(json['questionTypes']),
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'questionTypes': questionTypes,
      };
}

class CompoundItem {
  final String id;
  final String name;
  final String? commonName;
  final String formula;
  final String organicType;
  final String family;
  final String difficulty;
  final String state;
  final List<CompositionEntry> composition;
  final MolarMass molarMass;
  final String summary;
  final CompoundProperties properties;
  final List<String> uses;
  final List<String> everydayExamples;
  final SafetyInfo safety;
  final String funFact;
  final List<String> learningTags;
  final QuizData quizData;

  const CompoundItem({
    required this.id,
    required this.name,
    this.commonName,
    required this.formula,
    this.organicType = '',
    this.family = '',
    this.difficulty = 'basic',
    this.state = '',
    this.composition = const [],
    this.molarMass = const MolarMass(value: 0, unit: 'g/mol'),
    this.summary = '',
    this.properties = const CompoundProperties(),
    this.uses = const [],
    this.everydayExamples = const [],
    this.safety = const SafetyInfo(level: '', description: ''),
    this.funFact = '',
    this.learningTags = const [],
    this.quizData = const QuizData(),
  });

  factory CompoundItem.fromJson(Map<String, dynamic> json) {
    return CompoundItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      commonName: _nullableString(json['commonName']),
      formula: (json['formula'] ?? '').toString(),
      organicType: (json['organicType'] ?? '').toString(),
      family: (json['family'] ?? '').toString(),
      difficulty: (json['difficulty'] ?? 'basic').toString(),
      state: (json['state'] ?? '').toString(),
      composition: _mapList(json['composition'])
          .map(CompositionEntry.fromJson)
          .toList(growable: false),
      molarMass: MolarMass.fromJson(_map(json['molarMass'])),
      summary: (json['summary'] ?? '').toString(),
      properties: CompoundProperties.fromJson(_map(json['properties'])),
      uses: _stringList(json['uses']),
      everydayExamples: _stringList(json['everydayExamples']),
      safety: SafetyInfo.fromJson(_map(json['safety'])),
      funFact: (json['funFact'] ?? '').toString(),
      learningTags: _stringList(json['learningTags']),
      quizData: QuizData.fromJson(_map(json['quizData'])),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (commonName != null) 'commonName': commonName,
        'formula': formula,
        'organicType': organicType,
        'family': family,
        'difficulty': difficulty,
        'state': state,
        'composition': composition.map((entry) => entry.toJson()).toList(),
        'molarMass': molarMass.toJson(),
        'summary': summary,
        'properties': properties.toJson(),
        'uses': uses,
        'everydayExamples': everydayExamples,
        'safety': safety.toJson(),
        'funFact': funFact,
        'learningTags': learningTags,
        'quizData': quizData.toJson(),
      };

  String get formattedMolarMass => molarMass.formatted;
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

List<Map<String, dynamic>> _mapList(Object? value) {
  if (value is! Iterable) return const [];
  return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
}

List<String> _stringList(Object? value) {
  if (value is! Iterable) return const [];
  return value
      .map((item) => item.toString().trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

String? _nullableString(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}
