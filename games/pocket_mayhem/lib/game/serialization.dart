import 'dart:convert';
import 'model.dart';

/// Loads the explicit, offline authoring records compiled into the application.
/// Unknown mechanisms and malformed fields fail instead of changing the rules.
List<GameLevel> decodeLevels(String source) => List.unmodifiable(
  (jsonDecode(source) as List).map(
    (item) => decodeLevel(item as Map<String, dynamic>),
  ),
);

GameLevel decodeLevel(Map<String, dynamic> data) {
  double number(dynamic value) => (value as num).toDouble();
  Vec2 point(dynamic value) => Vec2(number(value['x']), number(value['y']));
  List<String> strings(dynamic value) =>
      List.unmodifiable((value as List? ?? const []).cast<String>());
  List<Placement> placements(dynamic value) => List.unmodifiable(
    (value as List).map(
      (p) => Placement(p[0] as String, p[1] as int, p[2] as int),
    ),
  );
  PartKind kind(dynamic value) => PartKind.values.byName(value as String);
  MasteryGoal? mastery(dynamic value) => value == null
      ? null
      : MasteryGoal(
          id: value['id'] as String,
          title: value['title'] as String,
          description: value['description'] as String,
          solution: placements(value['solution']),
          requiredCheckpointIds: strings(value['requiredCheckpointIds']),
          forbiddenPartIds: strings(value['forbiddenPartIds']),
          maxGadgetsUsed: value['maxGadgetsUsed'] as int?,
        );
  final bounds = data['goal'] as List;
  final level = GameLevel(
    id: data['id'] as int,
    title: data['title'] as String,
    subtitle: data['subtitle'] as String,
    worldIndex: data['worldIndex'] as int,
    parTime: number(data['parTime']),
    source: point(data['source']),
    sourceVelocity: data['sourceVelocity'] == null
        ? Vec2.zero
        : point(data['sourceVelocity']),
    goal: RectBounds(
      number(bounds[0]),
      number(bounds[1]),
      number(bounds[2]),
      number(bounds[3]),
    ),
    fixedParts: List.unmodifiable(
      (data['fixedParts'] as List).map(
        (p) => Part(
          id: p['id'] as String,
          kind: kind(p['kind']),
          position: point(p['position']),
          rotation: number(p['rotation']),
          length: number(p['length']),
          strength: number(p['strength']),
          switchId: p['switchId'] as String?,
        ),
      ),
    ),
    gadgets: List.unmodifiable(
      (data['gadgets'] as List).map(
        (g) => Gadget(
          id: g['id'] as String,
          kind: kind(g['kind']),
          length: number(g['length']),
          angles: List.unmodifiable((g['angles'] as List).map(number)),
          strength: number(g['strength']),
          switchId: g['switchId'] as String?,
        ),
      ),
    ),
    sockets: List.unmodifiable((data['sockets'] as List).map(point)),
    initialPlacements: placements(data['initialPlacements']),
    solution: placements(data['solution']),
    switches: List.unmodifiable(
      (data['switches'] as List? ?? const []).map(
        (s) => SwitchZone(
          id: s['id'] as String,
          position: point(s['position']),
          radius: number(s['radius']),
          delay: number(s['delay']),
        ),
      ),
    ),
    checkpoints: List.unmodifiable(
      (data['checkpoints'] as List? ?? const []).map(
        (c) => Checkpoint(
          id: c['id'] as String,
          position: point(c['position']),
          radius: number(c['radius']),
        ),
      ),
    ),
    requiredCheckpointIds: strings(data['requiredCheckpointIds']),
    hints: strings(data['hints']),
    decision: data['decision'] as String? ?? '',
    contentVersion: data['contentVersion'] as int? ?? 1,
    craftGoal: mastery(data['craftGoal']),
    remixGoal: mastery(data['remixGoal']),
  );
  level.resolveParts(level.initialPlacements);
  level.resolveParts(level.solution);
  return level;
}
