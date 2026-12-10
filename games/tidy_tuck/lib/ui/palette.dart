import 'package:flutter/material.dart';

/// Tidy Tuck colours. Warm paper, wooden frames, soft felt.
abstract final class TT {
  static const paper = Color(0xFFFBF4E6);
  static const paperDeep = Color(0xFFF3E7CF);
  static const card = Color(0xFFFFFBF3);
  static const ink = Color(0xFF3B2F2A);
  static const inkSoft = Color(0xFF6F6058);
  static const line = Color(0xFFE6D8BF);
  static const coral = Color(0xFFE9765E);
  static const coralDeep = Color(0xFFC85A44);
  static const butter = Color(0xFFF4C35E);
  static const sage = Color(0xFF7FAF8E);
  static const sageDeep = Color(0xFF4E8463);
  static const sky = Color(0xFF79AEDB);
  static const wood = Color(0xFFD49A5E);
  static const woodDeep = Color(0xFF8A5A33);
  static const ghostOk = Color(0xFF5FA47A);
  static const ghostBad = Color(0xFFE07A62);
  static const star = Color(0xFFF2B83F);
}

/// Look of one room: its background, felt, box frame and accent.
class RoomStyle {
  const RoomStyle({
    required this.background,
    required this.felt,
    required this.frame,
    required this.accent,
    required this.icon,
  });

  final Color background;
  final Color felt;
  final Color frame;
  final Color accent;

  /// Item id used as the room's icon.
  final String icon;

  Color get frameDeep => Color.lerp(frame, Colors.black, .34)!;
  Color get feltDeep => Color.lerp(felt, Colors.black, .12)!;
}

const List<RoomStyle> roomStyles = [
  RoomStyle(background: Color(0xFFFCEFE0), felt: Color(0xFFCFE3CF), frame: Color(0xFFD9A066), accent: Color(0xFFE9765E), icon: 'oven_mitt'),
  RoomStyle(background: Color(0xFFEDF3FB), felt: Color(0xFFD5E1F3), frame: Color(0xFF7FA3D6), accent: Color(0xFF4F7FC0), icon: 'sticky_notes'),
  RoomStyle(background: Color(0xFFFFF0E6), felt: Color(0xFFFCE1C6), frame: Color(0xFFEE8A6B), accent: Color(0xFFD9674A), icon: 'sandwich'),
  RoomStyle(background: Color(0xFFFBEEF3), felt: Color(0xFFF3D6DF), frame: Color(0xFFAEB9C4), accent: Color(0xFFC8607E), icon: 'yarn'),
  RoomStyle(background: Color(0xFFF0F6E8), felt: Color(0xFFE9E1C9), frame: Color(0xFFE2B04A), accent: Color(0xFF6E9E4F), icon: 'duck'),
  RoomStyle(background: Color(0xFFEDF1F3), felt: Color(0xFFD6DEE4), frame: Color(0xFFD9574F), accent: Color(0xFFB8433C), icon: 'hammer'),
  RoomStyle(background: Color(0xFFF3EEFA), felt: Color(0xFFE1D7F1), frame: Color(0xFF8C6BB1), accent: Color(0xFF7356A0), icon: 'shirt'),
  RoomStyle(background: Color(0xFFFDF5E2), felt: Color(0xFFF5E4C1), frame: Color(0xFFC8955A), accent: Color(0xFFD9674A), icon: 'watermelon'),
];

RoomStyle styleForRoom(int room) => roomStyles[room.clamp(0, roomStyles.length - 1)];

enum ZonePattern { dots, stripes, checks, waves }

/// Compartment felt: colour plus a pattern, so colour is never the only cue.
class ZoneStyle {
  const ZoneStyle(this.color, this.pattern, this.name);
  final Color color;
  final ZonePattern pattern;
  final String name;
}

const Map<int, ZoneStyle> zoneStyles = {
  1: ZoneStyle(Color(0xFFBFD8F0), ZonePattern.dots, 'blue dots'),
  2: ZoneStyle(Color(0xFFF6C2B4), ZonePattern.stripes, 'coral stripes'),
  3: ZoneStyle(Color(0xFFF5DE9A), ZonePattern.checks, 'yellow checks'),
  4: ZoneStyle(Color(0xFFCBE5C0), ZonePattern.waves, 'green waves'),
};

/// Pair markers: each pair in a box gets its own heart colour.
const List<Color> pairColors = [Color(0xFFE9637E), Color(0xFF6C8FE0), Color(0xFF4FAE7B)];
