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

enum PartKind { ramp, spring, fan }

class Part {
  final String id;
  final PartKind kind;
  final Vec2 position;
  final double rotation;
  final double length;
  final double strength;
  final bool movable;
  const Part({
    required this.id,
    required this.kind,
    required this.position,
    this.rotation = 0,
    this.length = 100,
    this.strength = 560,
    this.movable = false,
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
  const Gadget({
    required this.id,
    required this.kind,
    this.length = 100,
    this.angles = const [-0.6, 0, 0.6],
    this.strength = 560,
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
  });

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
        ),
      );
    }
    return List.unmodifiable(resolved);
  }
}
