import 'dart:math' as math;
import 'model.dart';

enum SimulationStatus { running, won, lost }

class Impact {
  final String partId;
  final Vec2 position;
  final double speed;
  final double time;
  const Impact(this.partId, this.position, this.speed, this.time);
}

/// Small deterministic 2D kernel. Identical placements produce identical runs.
/// Coordinates are logical pixels, seconds, and pixels per second.
class Simulation {
  static const double fixedStep = 1 / 120;
  static const double gravity = 520;
  static const double timeLimit = 15;
  static const int maxStepsPerAdvance = 12;
  final GameLevel level;
  final List<Part> parts;
  final List<Part> _bowlWalls;
  Vec2 ballPosition;
  Vec2 ballVelocity;
  SimulationStatus status = SimulationStatus.running;
  double elapsed = 0;
  String? failReason;
  int impactCount = 0;
  final List<Impact> impacts = [];
  final Set<String> touchedParts = {};
  final Set<String> triggeredSwitches = {};
  final Set<String> collectedCheckpoints = {};
  final Map<String, double> _switchTimes = {};
  double _accumulator = 0;
  double _stillTime = 0;
  final Map<String, double> _lastSpring = {};

  Simulation(this.level, List<Placement> placements)
    : parts = level.resolveParts(placements),
      _bowlWalls = _makeBowlWalls(level.goal),
      ballPosition = level.source,
      ballVelocity = level.sourceVelocity;

  static List<Part> _makeBowlWalls(RectBounds goal) => [
    Part(
      id: 'bowl-left',
      kind: PartKind.ramp,
      position: Vec2(goal.left, goal.top + goal.height / 2),
      rotation: math.pi / 2,
      length: goal.height,
    ),
    Part(
      id: 'bowl-right',
      kind: PartKind.ramp,
      position: Vec2(goal.right, goal.top + goal.height / 2),
      rotation: math.pi / 2,
      length: goal.height,
    ),
    Part(
      id: 'bowl-base',
      kind: PartKind.ramp,
      position: Vec2(goal.center.x, goal.bottom),
      length: goal.width,
    ),
  ];

  bool get finished => status != SimulationStatus.running;

  /// Switches latch for the current attempt. Delays are simulation time only.
  double switchProgress(String id) {
    final triggered = _switchTimes[id];
    if (triggered == null) return 0;
    final matches = level.switches.where((zone) => zone.id == id);
    if (matches.isEmpty) return 0;
    final delay = matches.first.delay;
    return delay <= 0 ? 1 : ((elapsed - triggered) / delay).clamp(0.0, 1.0);
  }

  bool isPartActive(Part part) {
    final id = part.switchId;
    if (id == null) return true;
    final activated = triggeredSwitches.contains(id) && switchProgress(id) >= 1;
    return part.kind == PartKind.gate ? !activated : activated;
  }

  bool meets(MasteryGoal goal) =>
      status == SimulationStatus.won &&
      goal.requiredCheckpointIds.every(collectedCheckpoints.contains) &&
      !goal.forbiddenPartIds.any(touchedParts.contains) &&
      (goal.maxGadgetsUsed == null ||
          parts.where((p) => p.movable && touchedParts.contains(p.id)).length <=
              goal.maxGadgetsUsed!);

  /// Swept-circle sensor detection avoids skipping a thin target at high speed.
  bool _crossesZone(Vec2 previous, Vec2 center, double radius) {
    final travel = ballPosition - previous;
    final amount = travel.lengthSquared < 1e-12
        ? 0.0
        : ((center - previous).dot(travel) / travel.lengthSquared).clamp(
            0.0,
            1.0,
          );
    return (center - (previous + travel * amount)).length <=
        radius + biscuitRadius;
  }

  void _sensors(Vec2 previous) {
    for (final zone in level.switches) {
      if (!triggeredSwitches.contains(zone.id) &&
          _crossesZone(previous, zone.position, zone.radius)) {
        triggeredSwitches.add(zone.id);
        _switchTimes[zone.id] = elapsed;
      }
    }
    for (final checkpoint in level.checkpoints) {
      if (_crossesZone(previous, checkpoint.position, checkpoint.radius)) {
        collectedCheckpoints.add(checkpoint.id);
      }
    }
  }

  /// Excess wall time is deliberately discarded: backgrounding never skips a run.
  void advance(double seconds) {
    if (finished || !seconds.isFinite || seconds <= 0) return;
    _accumulator += math.min(seconds, fixedStep * maxStepsPerAdvance);
    var steps = 0;
    while (_accumulator + 1e-10 >= fixedStep &&
        steps < maxStepsPerAdvance &&
        !finished) {
      _accumulator -= fixedStep;
      _integrate();
      steps++;
    }
  }

  void step(double seconds) => advance(seconds);

  void _integrate() {
    elapsed += fixedStep;
    final previousPosition = ballPosition;
    var acceleration = const Vec2(0, gravity);
    for (final part in parts) {
      if (part.kind != PartKind.fan || !isPartActive(part)) continue;
      final relative = ballPosition - part.position;
      final forward = relative.dot(part.direction);
      final side = relative.dot(part.direction.perpendicular).abs();
      if (forward >= -8 && forward <= fanReach && side < fanHalfWidth) {
        final falloff = 1 - .35 * (math.max(0, forward) / fanReach);
        acceleration =
            acceleration + part.direction * (part.strength * falloff);
        touchedParts.add(part.id);
      }
    }
    ballVelocity = (ballVelocity + acceleration * fixedStep) * .9995;
    if (ballVelocity.length > 700) ballVelocity = ballVelocity.normalized * 700;
    ballPosition = ballPosition + ballVelocity * fixedStep;
    _sensors(previousPosition);
    // Two passes resolve corners without accumulating unstable forces.
    for (var pass = 0; pass < 2; pass++) {
      for (final part in parts) {
        if (part.kind != PartKind.fan && isPartActive(part)) _collide(part);
      }
      for (final wall in _bowlWalls) {
        _collide(wall);
      }
    }
    // A bowl catches only through its open top. Side entry, upward travel,
    // and grazing the rim cannot award a delivery.
    if (previousPosition.y < level.goal.top &&
        ballPosition.y >= level.goal.top &&
        ballVelocity.y > 0) {
      final fraction =
          (level.goal.top - previousPosition.y) /
          (ballPosition.y - previousPosition.y);
      final entryX =
          previousPosition.x + (ballPosition.x - previousPosition.x) * fraction;
      const clearance = biscuitRadius + 3;
      if (entryX >= level.goal.left + clearance &&
          entryX <= level.goal.right - clearance) {
        if (!level.requiredCheckpointIds.every(collectedCheckpoints.contains)) {
          _lose('Visit every marked delivery ring before the bowl.');
          return;
        }
        status = SimulationStatus.won;
        return;
      }
    }
    if (ballPosition.x < -35 ||
        ballPosition.x > boardWidth + 35 ||
        ballPosition.y > boardHeight + 30 ||
        ballPosition.y < -180) {
      _lose('The biscuit left the table.');
      return;
    }
    _stillTime = ballVelocity.length < 8 ? _stillTime + fixedStep : 0;
    if (_stillTime > 2.2) _lose('The biscuit got stuck.');
    if (elapsed >= timeLimit) _lose('The biscuit needs a clearer route.');
  }

  void _collide(Part part) {
    final a = part.start;
    final segment = part.end - a;
    final denominator = segment.lengthSquared;
    if (denominator < .001) return;
    final fraction = ((ballPosition - a).dot(segment) / denominator).clamp(
      0.0,
      1.0,
    );
    final nearest = a + segment * fraction;
    final offset = ballPosition - nearest;
    final distance = offset.length;
    const radius = biscuitRadius + 3;
    if (distance >= radius) return;
    var normal = distance > .00001
        ? offset * (1 / distance)
        : part.direction.perpendicular;
    if (distance <= .00001 && normal.dot(ballVelocity) > 0) {
      normal = normal * -1;
    }
    ballPosition = nearest + normal * (radius + .015);
    final approach = ballVelocity.dot(normal);
    if (approach >= 0) return;
    touchedParts.add(part.id);
    final springReady =
        part.kind == PartKind.spring &&
        elapsed - (_lastSpring[part.id] ?? -100) > .12;
    final restitution = springReady
        ? .95
        : part.kind == PartKind.bumper
        ? .82
        : .18;
    ballVelocity = ballVelocity - normal * ((1 + restitution) * approach);
    if (part.kind == PartKind.belt) {
      // A fixed belt applies bounded tangent drive only while in contact.
      final tangentSpeed = ballVelocity.dot(part.direction);
      ballVelocity =
          ballVelocity +
          part.direction *
              ((part.strength - tangentSpeed).clamp(
                -1200 * fixedStep,
                1200 * fixedStep,
              ));
    }
    if (springReady && approach < -25) {
      // A loaded spring returns stored energy as a finite normal impulse.
      ballVelocity = ballVelocity + normal * part.strength;
      _lastSpring[part.id] = elapsed;
    }
    if (approach < -24) {
      impactCount++;
      impacts.add(Impact(part.id, nearest, -approach, elapsed));
      if (impacts.length > 32) impacts.removeAt(0);
    }
  }

  void _lose(String reason) {
    status = SimulationStatus.lost;
    failReason = reason;
  }
}
