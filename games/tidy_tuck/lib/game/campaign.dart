import 'dart:convert';

import 'level.dart';

/// Parses the bundled campaign file (assets/levels/campaign.json).
List<Level> parseCampaign(String source) {
  final data = jsonDecode(source) as Map<String, dynamic>;
  if (data['format'] != 1) throw const FormatException('Unknown campaign format');
  return List.unmodifiable([
    for (final l in data['levels'] as List) Level.fromJson(l as Map<String, dynamic>),
  ]);
}

String encodeCampaign(List<Level> levels, {String? generatedBy}) =>
    const JsonEncoder.withIndent(null).convert({
      'format': 1,
      'generatedBy': ?generatedBy,
      'levels': [for (final l in levels) l.toJson()],
    });
