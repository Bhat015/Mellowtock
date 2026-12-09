import 'dart:math' as math;

const double boardWidth = 400;
const double boardHeight = 520;
const double biscuitRadius = 9;
const double fanReach = 160;
const double fanHalfWidth = 55;

class Vec2 {
  final double x;
  final double y;
  const Vec2(this.x, this.y);
  static const zero = Vec2(0, 0);
  Vec2 operator +(Vec2 other) => Vec2(x + other.x, y + other.y);
  Vec2 operator -(Vec2 other) => Vec2(x - other.x, y - other.y);
  Vec2 operator *(double scalar) => Vec2(x * scalar, y * scalar);
  double dot(Vec2 other) => x * other.x + y * other.y;
  double get lengthSquared => x * x + y * y;
  double get length => math.sqrt(lengthSquared);
  Vec2 get normalized => length > 0.00001 ? this * (1 / length) : zero;
  Vec2 get perpendicular => Vec2(-y, x);
  @override
  String toString() => 'Vec2(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)})';
}

class RectBounds {
  final double left;
  final double top;
  final double width;
  final double height;
  const RectBounds(this.left, this.top, this.width, this.height);
  double get right => left + width;
  double get bottom => top + height;
  Vec2 get center => Vec2(left + width / 2, top + height / 2);
  bool contains(Vec2 p) =>
      p.x >= left && p.x <= right && p.y >= top && p.y <= bottom;
}

enum PartKind { ramp, spring, fan, bumper, belt, gate }

class Part {
  final String id;
  final PartKind kind;
  final Vec2 position;
  final double rotation;
  final double length;
  final double strength;
  final bool movable;

  /// A gate retracts after this switch; other linked mechanisms start then.
  final String? switchId;
  const Part({
    required this.id,
    required this.kind,
    required this.position,
    this.rotation = 0,
    this.length = 100,
    this.strength = 560,
    this.movable = false,
    this.switchId,
  });
  Vec2 get direction => Vec2(math.cos(rotation), math.sin(rotation));
  Vec2 get start => position - direction * (length / 2);
  Vec2 get end => position + direction * (length / 2);
}

class Gadget {
  final String id;
  final PartKind kind;
  final double length;
  final List<double> angles;
  final double strength;
  final String? switchId;
  const Gadget({
    required this.id,
    required this.kind,
    this.length = 100,
    this.angles = const [-0.6, 0, 0.6],
    this.strength = 560,
    this.switchId,
  });
}

/// Contact sensor with a visible, bounded relay delay. It is not a rigid body.
class SwitchZone {
  final String id;
  final Vec2 position;
  final double radius;
  final double delay;
  const SwitchZone({
    required this.id,
    required this.position,
    this.radius = 22,
    this.delay = 0,
  });
}

class Checkpoint {
  final String id;
  final Vec2 position;
  final double radius;
  const Checkpoint({
    required this.id,
    required this.position,
    this.radius = 18,
  });
}

/// Optional, authored accomplishment. Its saved solution is validation data,
/// never an alternate success flag. Simulation.meets evaluates observed events.
class MasteryGoal {
  final String id;
  final String title;
  final String description;
  final List<Placement> solution;
  final List<String> requiredCheckpointIds;
  final List<String> forbiddenPartIds;
  final int? maxGadgetsUsed;
  const MasteryGoal({
    required this.id,
    required this.title,
    required this.description,
    required this.solution,
    this.requiredCheckpointIds = const [],
    this.forbiddenPartIds = const [],
    this.maxGadgetsUsed,
  });
}

class Placement {
  final String gadgetId;
  final int socketIndex;
  final int rotationIndex;
  const Placement(this.gadgetId, this.socketIndex, this.rotationIndex);
  Placement copyWith({int? socketIndex, int? rotationIndex}) => Placement(
    gadgetId,
    socketIndex ?? this.socketIndex,
    rotationIndex ?? this.rotationIndex,
  );
  @override
  String toString() => 'Placement(\'$gadgetId\', $socketIndex, $rotationIndex)';
}

class GameLevel {
  final int id;
  final String title;
  final String subtitle;
  final int worldIndex;
  final double parTime;
  final Vec2 source;
  final Vec2 sourceVelocity;
  final RectBounds goal;
  final List<Part> fixedParts;
  final List<Gadget> gadgets;
  final List<Vec2> sockets;
  final List<Placement> initialPlacements;
  final List<Placement> solution;
  final List<SwitchZone> switches;
  final List<Checkpoint> checkpoints;
  final List<String> requiredCheckpointIds;
  final List<String> hints;
  final String decision;
  final int contentVersion;
  final MasteryGoal? craftGoal;
  final MasteryGoal? remixGoal;
  const GameLevel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.worldIndex = 0,
    this.parTime = 6,
    required this.source,
    this.sourceVelocity = Vec2.zero,
    required this.goal,
    this.fixedParts = const [],
    required this.gadgets,
    required this.sockets,
    required this.initialPlacements,
    required this.solution,
    this.switches = const [],
    this.checkpoints = const [],
    this.requiredCheckpointIds = const [],
    this.hints = const [],
    this.decision = '',
    this.contentVersion = 1,
    this.craftGoal,
    this.remixGoal,
  });

  GameLevel copyWith({
    int? id,
    String? title,
    String? subtitle,
    int? worldIndex,
    double? parTime,
    Vec2? source,
    Vec2? sourceVelocity,
    RectBounds? goal,
    List<Part>? fixedParts,
    List<Gadget>? gadgets,
    List<Vec2>? sockets,
    List<Placement>? initialPlacements,
    List<Placement>? solution,
    List<SwitchZone>? switches,
    List<Checkpoint>? checkpoints,
    List<String>? requiredCheckpointIds,
    List<String>? hints,
    String? decision,
    int? contentVersion,
    MasteryGoal? craftGoal,
    MasteryGoal? remixGoal,
  }) => GameLevel(
    id: id ?? this.id,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    worldIndex: worldIndex ?? this.worldIndex,
    parTime: parTime ?? this.parTime,
    source: source ?? this.source,
    sourceVelocity: sourceVelocity ?? this.sourceVelocity,
    goal: goal ?? this.goal,
    fixedParts: fixedParts ?? this.fixedParts,
    gadgets: gadgets ?? this.gadgets,
    sockets: sockets ?? this.sockets,
    initialPlacements: initialPlacements ?? this.initialPlacements,
    solution: solution ?? this.solution,
    switches: switches ?? this.switches,
    checkpoints: checkpoints ?? this.checkpoints,
    requiredCheckpointIds: requiredCheckpointIds ?? this.requiredCheckpointIds,
    hints: hints ?? this.hints,
    decision: decision ?? this.decision,
    contentVersion: contentVersion ?? this.contentVersion,
    craftGoal: craftGoal ?? this.craftGoal,
    remixGoal: remixGoal ?? this.remixGoal,
  );

  /// Invalid, duplicate, or missing placements are rejected before simulation.
  /// A socket holds one gadget; swapping is the UI's responsibility.
  List<Part> resolveParts(List<Placement> placements) {
    if (placements.length != gadgets.length) {
      throw ArgumentError('Every gadget needs exactly one placement.');
    }
    final seenIds = <String>{};
    final seenSockets = <int>{};
    final resolved = <Part>[...fixedParts];
    for (final p in placements) {
      if (!seenIds.add(p.gadgetId)) {
        throw ArgumentError('Duplicate gadget ${p.gadgetId}.');
      }
      final candidates = gadgets.where((g) => g.id == p.gadgetId);
      if (candidates.isEmpty) {
        throw ArgumentError('Unknown gadget ${p.gadgetId}.');
      }
      final gadget = candidates.first;
      if (p.socketIndex < 0 || p.socketIndex >= sockets.length) {
        throw ArgumentError('Invalid socket ${p.socketIndex}.');
      }
      if (!seenSockets.add(p.socketIndex)) {
        throw ArgumentError('Socket already occupied.');
      }
      if (p.rotationIndex < 0 || p.rotationIndex >= gadget.angles.length) {
        throw ArgumentError('Invalid rotation ${p.rotationIndex}.');
      }
      resolved.add(
        Part(
          id: gadget.id,
          kind: gadget.kind,
          position: sockets[p.socketIndex],
          rotation: gadget.angles[p.rotationIndex],
          length: gadget.length,
          strength: gadget.strength,
          movable: true,
          switchId: gadget.switchId,
        ),
      );
    }
    return List.unmodifiable(resolved);
  }
}
