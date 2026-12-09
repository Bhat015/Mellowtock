import 'model.dart';

const _ramp = Gadget(
  id: 'ramp',
  kind: PartKind.ramp,
  length: 112,
  angles: [-.65, 0, .65],
);
const _secondRamp = Gadget(
  id: 'ramp2',
  kind: PartKind.ramp,
  length: 112,
  angles: [-.65, 0, .65],
);
const _fan = Gadget(
  id: 'fan',
  kind: PartKind.fan,
  angles: [-1.57, -.78, 0, .78, 1.57, 3.14],
  strength: 700,
);
const _secondFan = Gadget(
  id: 'fan2',
  kind: PartKind.fan,
  angles: [-1.57, -.78, 0, .78, 1.57, 3.14],
  strength: 700,
);
const _spring = Gadget(
  id: 'spring',
  kind: PartKind.spring,
  length: 86,
  angles: [-.48, 0, .48],
  strength: 110,
);
const _gentleSpring = Gadget(
  id: 'spring',
  kind: PartKind.spring,
  length: 86,
  angles: [-.30, 0, .30],
  strength: 70,
);
const _secondSpring = Gadget(
  id: 'spring2',
  kind: PartKind.spring,
  length: 86,
  angles: [-.30, 0, .30],
  strength: 70,
);

/// Authored boards, not random generation. Every recorded solution is exercised
/// by the production physics kernel in test/game/levels_test.dart.
const workshopLevels = <GameLevel>[
  GameLevel(
    id: 1,
    title: 'First bite',
    subtitle:
        'A little tilt goes a long way. Tap Let it roll to deliver your first biscuit.',
    parTime: 3,
    source: Vec2(80, 45),
    goal: RectBounds(260, 445, 56, 34),
    gadgets: [_ramp],
    sockets: [Vec2(80, 170), Vec2(220, 270), Vec2(80, 330)],
    initialPlacements: [Placement('ramp', 0, 2)],
    solution: [Placement('ramp', 0, 2)],
  ),
  GameLevel(
    id: 2,
    title: 'The other way',
    subtitle:
        'Tap the ramp, then rotate it. The bowl is on the left this time.',
    parTime: 3,
    source: Vec2(315, 45),
    goal: RectBounds(73, 445, 56, 34),
    gadgets: [_ramp],
    sockets: [Vec2(310, 170), Vec2(180, 250), Vec2(310, 330)],
    initialPlacements: [Placement('ramp', 0, 2)],
    solution: [Placement('ramp', 0, 0)],
  ),
  GameLevel(
    id: 3,
    title: 'Under the shelf',
    subtitle: 'The fixed divider blocks the high road. Try a lower socket.',
    parTime: 3,
    source: Vec2(170, 45),
    goal: RectBounds(304, 445, 56, 34),
    fixedParts: [
      Part(
        id: 'divider',
        kind: PartKind.ramp,
        position: Vec2(230, 165),
        rotation: 1.5707963267948966,
        length: 210,
      ),
    ],
    gadgets: [_ramp],
    sockets: [Vec2(170, 300), Vec2(170, 160), Vec2(280, 240)],
    initialPlacements: [Placement('ramp', 1, 2)],
    solution: [Placement('ramp', 0, 2)],
  ),
  GameLevel(
    id: 4,
    title: 'A gentle nudge',
    subtitle:
        'Fans push through the striped air zone. Aim one across the falling path.',
    parTime: 3,
    source: Vec2(160, 45),
    goal: RectBounds(220, 445, 56, 34),
    gadgets: [_fan],
    sockets: [Vec2(50, 200), Vec2(270, 200), Vec2(200, 350)],
    initialPlacements: [Placement('fan', 1, 2)],
    solution: [Placement('fan', 0, 1)],
  ),
  GameLevel(
    id: 5,
    title: 'Spring snack',
    worldIndex: 1,
    subtitle:
        'Springs bounce. A small tilt sends the biscuit on a much longer trip.',
    parTime: 4,
    source: Vec2(190, 130),
    goal: RectBounds(322, 445, 56, 34),
    gadgets: [
      Gadget(
        id: 'spring',
        kind: PartKind.spring,
        length: 86,
        angles: [-.10, 0, .10],
        strength: 45,
      ),
    ],
    sockets: [Vec2(190, 320), Vec2(80, 300), Vec2(300, 300)],
    initialPlacements: [Placement('spring', 0, 0)],
    solution: [Placement('spring', 0, 2)],
  ),
  GameLevel(
    id: 6,
    title: 'The switchback',
    worldIndex: 1,
    subtitle: 'Send it right, then turn it back. Two ramps make one route.',
    parTime: 4,
    source: Vec2(80, 45),
    goal: RectBounds(171, 445, 54, 34),
    gadgets: [_ramp, _secondRamp],
    sockets: [
      Vec2(80, 150),
      Vec2(190, 280),
      Vec2(290, 390),
      Vec2(240, 170),
      Vec2(100, 360),
    ],
    initialPlacements: [Placement('ramp', 0, 0), Placement('ramp2', 1, 1)],
    solution: [Placement('ramp', 0, 2), Placement('ramp2', 2, 0)],
  ),
  GameLevel(
    id: 7,
    title: 'Air mail',
    worldIndex: 1,
    subtitle:
        'One fan starts the drift. The other gives it time to reach the bowl.',
    parTime: 3,
    source: Vec2(190, 45),
    goal: RectBounds(299, 445, 44, 34),
    gadgets: [_fan, _secondFan],
    sockets: [Vec2(75, 170), Vec2(300, 170), Vec2(70, 330), Vec2(310, 330)],
    initialPlacements: [Placement('fan', 1, 2), Placement('fan2', 2, 4)],
    solution: [Placement('fan', 0, 1), Placement('fan2', 3, 0)],
  ),
  GameLevel(
    id: 8,
    title: 'Easy does it',
    worldIndex: 1,
    subtitle: 'A ramp gives speed. A headwind takes just enough away.',
    parTime: 3,
    source: Vec2(90, 45),
    goal: RectBounds(194, 445, 46, 34),
    gadgets: [_ramp, _fan],
    sockets: [Vec2(90, 160), Vec2(210, 280), Vec2(50, 330), Vec2(300, 220)],
    initialPlacements: [Placement('ramp', 0, 0), Placement('fan', 3, 2)],
    solution: [Placement('ramp', 0, 2), Placement('fan', 1, 5)],
  ),
  GameLevel(
    id: 9,
    title: 'Second helping',
    worldIndex: 2,
    subtitle: 'A downward journey becomes a bounce back toward the middle.',
    parTime: 4,
    source: Vec2(310, 45),
    goal: RectBounds(165, 445, 48, 34),
    gadgets: [_ramp, _spring],
    sockets: [
      Vec2(310, 170),
      Vec2(200, 300),
      Vec2(90, 380),
      Vec2(190, 170),
      Vec2(300, 390),
    ],
    initialPlacements: [Placement('ramp', 0, 2), Placement('spring', 1, 1)],
    solution: [Placement('ramp', 0, 0), Placement('spring', 2, 2)],
  ),
  GameLevel(
    id: 10,
    title: 'Floating breakfast',
    worldIndex: 2,
    subtitle: 'Push across the spring, then let the bounce do the hard work.',
    parTime: 5,
    source: Vec2(180, 45),
    goal: RectBounds(236, 445, 52, 34),
    gadgets: [_spring, _fan],
    sockets: [
      Vec2(180, 250),
      Vec2(50, 160),
      Vec2(310, 160),
      Vec2(70, 350),
      Vec2(310, 350),
    ],
    initialPlacements: [Placement('spring', 0, 0), Placement('fan', 2, 2)],
    solution: [Placement('spring', 0, 1), Placement('fan', 1, 3)],
  ),
  GameLevel(
    id: 11,
    title: 'The long way round',
    worldIndex: 2,
    subtitle: 'Ramp, breeze, bounce. Give every part a place in the chain.',
    parTime: 6,
    source: Vec2(80, 45),
    goal: RectBounds(196, 445, 48, 34),
    gadgets: [_ramp, _spring, _fan],
    sockets: [
      Vec2(80, 150),
      Vec2(200, 270),
      Vec2(60, 330),
      Vec2(310, 380),
      Vec2(280, 150),
    ],
    initialPlacements: [
      Placement('ramp', 0, 0),
      Placement('spring', 1, 1),
      Placement('fan', 2, 4),
    ],
    solution: [
      Placement('ramp', 0, 2),
      Placement('spring', 3, 0),
      Placement('fan', 1, 1),
    ],
  ),
  GameLevel(
    id: 12,
    title: 'Ridiculous delivery',
    worldIndex: 2,
    subtitle:
        'Cross the table, bounce, and sail all the way back. Breakfast is served.',
    parTime: 5,
    source: Vec2(320, 45),
    goal: RectBounds(339, 445, 52, 34),
    gadgets: [_ramp, _spring, _fan],
    sockets: [
      Vec2(320, 150),
      Vec2(210, 280),
      Vec2(330, 340),
      Vec2(80, 380),
      Vec2(120, 150),
    ],
    initialPlacements: [
      Placement('ramp', 0, 2),
      Placement('spring', 1, 0),
      Placement('fan', 2, 2),
    ],
    solution: [
      Placement('ramp', 0, 0),
      Placement('spring', 1, 1),
      Placement('fan', 4, 3),
    ],
  ),
  GameLevel(
    id: 13,
    title: 'Over the cupboard',
    subtitle:
        'Bounce above the tall divider. A headwind brings breakfast back down.',
    parTime: 4,
    source: Vec2(70, 60),
    goal: RectBounds(202, 400, 56, 34),
    fixedParts: [
      Part(
        id: 'cupboard',
        kind: PartKind.ramp,
        position: Vec2(200, 300),
        rotation: 1.5707963267948966,
        length: 250,
      ),
    ],
    gadgets: [_gentleSpring, _fan],
    sockets: [
      Vec2(70, 300),
      Vec2(300, 150),
      Vec2(250, 280),
      Vec2(70, 200),
      Vec2(330, 350),
    ],
    initialPlacements: [Placement('spring', 0, 0), Placement('fan', 4, 2)],
    solution: [Placement('spring', 3, 2), Placement('fan', 1, 5)],
  ),
  GameLevel(
    id: 14,
    title: 'Shelf hopper',
    subtitle: 'Clip the spring, bank off the shelf, and land at the far end.',
    parTime: 5,
    source: Vec2(100, 40),
    goal: RectBounds(338, 430, 56, 34),
    fixedParts: [
      Part(
        id: 'shelf',
        kind: PartKind.ramp,
        position: Vec2(190, 300),
        length: 240,
      ),
    ],
    gadgets: [_gentleSpring, _fan],
    sockets: [
      Vec2(100, 190),
      Vec2(280, 180),
      Vec2(320, 330),
      Vec2(50, 150),
      Vec2(100, 400),
    ],
    initialPlacements: [Placement('spring', 0, 1), Placement('fan', 2, 2)],
    solution: [Placement('spring', 3, 0), Placement('fan', 1, 5)],
  ),
  GameLevel(
    id: 15,
    title: 'Through the window',
    subtitle: 'Slip between the two dividers, then use the breeze as a brake.',
    parTime: 3,
    source: Vec2(80, 50),
    goal: RectBounds(192, 430, 52, 34),
    fixedParts: [
      Part(
        id: 'upper',
        kind: PartKind.ramp,
        position: Vec2(180, 125),
        rotation: 1.5707963267948966,
        length: 150,
      ),
      Part(
        id: 'lower',
        kind: PartKind.ramp,
        position: Vec2(180, 380),
        rotation: 1.5707963267948966,
        length: 180,
      ),
    ],
    gadgets: [_ramp, _fan],
    sockets: [
      Vec2(80, 180),
      Vec2(260, 300),
      Vec2(310, 150),
      Vec2(60, 350),
      Vec2(270, 390),
    ],
    initialPlacements: [Placement('ramp', 0, 0), Placement('fan', 2, 2)],
    solution: [Placement('ramp', 0, 2), Placement('fan', 1, 5)],
  ),
  GameLevel(
    id: 16,
    title: 'Return chute',
    subtitle:
        'The fixed chute starts the route. Catch its delivery with a spring.',
    parTime: 5,
    source: Vec2(330, 50),
    goal: RectBounds(55, 415, 48, 34),
    fixedParts: [
      Part(
        id: 'chute',
        kind: PartKind.ramp,
        position: Vec2(300, 160),
        rotation: -.65,
        length: 130,
      ),
    ],
    gadgets: [_gentleSpring, _fan],
    sockets: [
      Vec2(205, 300),
      Vec2(70, 220),
      Vec2(320, 340),
      Vec2(180, 160),
      Vec2(100, 380),
    ],
    initialPlacements: [Placement('spring', 0, 2), Placement('fan', 2, 2)],
    solution: [Placement('spring', 0, 1), Placement('fan', 3, 3)],
  ),
  GameLevel(
    id: 17,
    title: 'Three-point bank',
    worldIndex: 1,
    subtitle:
        'Spring to ramp to shelf. Let the fixed ledge complete the ricochet.',
    parTime: 5,
    source: Vec2(85, 40),
    goal: RectBounds(4, 310, 56, 34),
    fixedParts: [
      Part(
        id: 'ledge',
        kind: PartKind.ramp,
        position: Vec2(200, 230),
        length: 160,
      ),
    ],
    gadgets: [_ramp, _gentleSpring],
    sockets: [
      Vec2(85, 340),
      Vec2(290, 430),
      Vec2(85, 150),
      Vec2(300, 150),
      Vec2(190, 400),
    ],
    initialPlacements: [Placement('ramp', 0, 0), Placement('spring', 1, 1)],
    solution: [Placement('ramp', 3, 0), Placement('spring', 2, 2)],
  ),
  GameLevel(
    id: 18,
    title: 'Wind tunnel',
    worldIndex: 1,
    subtitle:
        'A crosswind starts the drift. An updraft steers it out of the tunnel.',
    parTime: 3,
    source: Vec2(200, 40),
    goal: RectBounds(236, 450, 56, 34),
    fixedParts: [
      Part(
        id: 'left',
        kind: PartKind.ramp,
        position: Vec2(120, 230),
        rotation: 1.5707963267948966,
        length: 240,
      ),
      Part(
        id: 'right',
        kind: PartKind.ramp,
        position: Vec2(280, 230),
        rotation: 1.5707963267948966,
        length: 240,
      ),
    ],
    gadgets: [_fan, _secondFan],
    sockets: [
      Vec2(65, 180),
      Vec2(300, 340),
      Vec2(65, 340),
      Vec2(300, 180),
      Vec2(195, 390),
    ],
    initialPlacements: [Placement('fan', 3, 2), Placement('fan2', 2, 4)],
    solution: [Placement('fan', 0, 1), Placement('fan2', 4, 1)],
  ),
  GameLevel(
    id: 19,
    title: 'Double bounce',
    worldIndex: 1,
    subtitle:
        'Two springboards trade the biscuit. Keep it clear of the center post.',
    parTime: 4,
    source: Vec2(90, 40),
    goal: RectBounds(17, 430, 48, 34),
    fixedParts: [
      Part(
        id: 'divider',
        kind: PartKind.ramp,
        position: Vec2(200, 320),
        rotation: 1.5707963267948966,
        length: 140,
      ),
    ],
    gadgets: [_gentleSpring, _secondSpring, _fan],
    sockets: [
      Vec2(90, 240),
      Vec2(290, 340),
      Vec2(50, 140),
      Vec2(330, 190),
      Vec2(200, 390),
    ],
    initialPlacements: [
      Placement('spring', 0, 0),
      Placement('spring2', 1, 2),
      Placement('fan', 2, 4),
    ],
    solution: [
      Placement('spring', 0, 0),
      Placement('spring2', 4, 0),
      Placement('fan', 2, 2),
    ],
  ),
  GameLevel(
    id: 20,
    title: 'Backspin',
    worldIndex: 1,
    subtitle:
        'Clear the post on the bounce. A returning breeze catches the overshoot.',
    parTime: 4,
    source: Vec2(320, 100),
    goal: RectBounds(178, 380, 48, 34),
    fixedParts: [
      Part(
        id: 'post',
        kind: PartKind.ramp,
        position: Vec2(230, 350),
        rotation: 1.5707963267948966,
        length: 150,
      ),
    ],
    gadgets: [_gentleSpring, _fan],
    sockets: [
      Vec2(320, 330),
      Vec2(100, 220),
      Vec2(190, 170),
      Vec2(320, 170),
      Vec2(90, 380),
    ],
    initialPlacements: [Placement('spring', 0, 2), Placement('fan', 1, 5)],
    solution: [Placement('spring', 0, 0), Placement('fan', 1, 2)],
  ),
  GameLevel(
    id: 21,
    title: 'Low ceiling',
    worldIndex: 2,
    subtitle:
        'Bank the bounce off the ceiling, then ride a breeze into the bowl.',
    parTime: 5,
    source: Vec2(70, 40),
    goal: RectBounds(199, 440, 48, 34),
    fixedParts: [
      Part(
        id: 'ceiling',
        kind: PartKind.ramp,
        position: Vec2(240, 140),
        length: 250,
      ),
    ],
    gadgets: [_ramp, _gentleSpring, _fan],
    sockets: [
      Vec2(70, 190),
      Vec2(260, 350),
      Vec2(330, 220),
      Vec2(90, 370),
      Vec2(200, 250),
    ],
    initialPlacements: [
      Placement('ramp', 0, 0),
      Placement('spring', 1, 2),
      Placement('fan', 2, 2),
    ],
    solution: [
      Placement('ramp', 0, 2),
      Placement('spring', 1, 0),
      Placement('fan', 2, 5),
    ],
  ),
  GameLevel(
    id: 22,
    title: 'The elbow',
    worldIndex: 2,
    subtitle:
        'The L-shaped wall is part of the machine. Use both of its sides.',
    parTime: 4,
    source: Vec2(320, 50),
    goal: RectBounds(143, 430, 48, 34),
    fixedParts: [
      Part(
        id: 'upper',
        kind: PartKind.ramp,
        position: Vec2(190, 240),
        length: 170,
      ),
      Part(
        id: 'side',
        kind: PartKind.ramp,
        position: Vec2(105, 330),
        rotation: 1.5707963267948966,
        length: 180,
      ),
    ],
    gadgets: [_ramp, _gentleSpring, _fan],
    sockets: [
      Vec2(320, 170),
      Vec2(200, 350),
      Vec2(330, 360),
      Vec2(55, 330),
      Vec2(160, 150),
    ],
    initialPlacements: [
      Placement('ramp', 0, 2),
      Placement('spring', 1, 2),
      Placement('fan', 2, 2),
    ],
    solution: [
      Placement('ramp', 3, 1),
      Placement('spring', 2, 0),
      Placement('fan', 0, 4),
    ],
  ),
  GameLevel(
    id: 23,
    title: 'Bowl on a shelf',
    worldIndex: 2,
    subtitle:
        'A spring starts this journey. Catch the return on the upper shelf.',
    parTime: 5,
    source: Vec2(340, 50),
    goal: RectBounds(183, 300, 48, 34),
    fixedParts: [
      Part(
        id: 'shelf',
        kind: PartKind.ramp,
        position: Vec2(150, 350),
        length: 180,
      ),
    ],
    gadgets: [_ramp, _gentleSpring, _fan],
    sockets: [
      Vec2(340, 180),
      Vec2(200, 420),
      Vec2(65, 220),
      Vec2(310, 350),
      Vec2(150, 150),
    ],
    initialPlacements: [
      Placement('ramp', 0, 2),
      Placement('spring', 1, 0),
      Placement('fan', 2, 5),
    ],
    solution: [
      Placement('ramp', 4, 0),
      Placement('spring', 0, 0),
      Placement('fan', 2, 1),
    ],
  ),
  GameLevel(
    id: 24,
    title: 'The breakfast machine',
    worldIndex: 2,
    subtitle:
        'Two fixed ledges, three tiny helpers, one beautifully unnecessary route.',
    parTime: 6,
    source: Vec2(80, 40),
    goal: RectBounds(231, 420, 48, 34),
    fixedParts: [
      Part(
        id: 'upper',
        kind: PartKind.ramp,
        position: Vec2(220, 170),
        rotation: 1.5707963267948966,
        length: 120,
      ),
      Part(
        id: 'lower',
        kind: PartKind.ramp,
        position: Vec2(150, 360),
        length: 150,
      ),
    ],
    gadgets: [_ramp, _gentleSpring, _fan],
    sockets: [
      Vec2(80, 150),
      Vec2(310, 400),
      Vec2(200, 270),
      Vec2(70, 320),
      Vec2(280, 150),
    ],
    initialPlacements: [
      Placement('ramp', 0, 0),
      Placement('spring', 1, 2),
      Placement('fan', 2, 2),
    ],
    solution: [
      Placement('ramp', 0, 2),
      Placement('spring', 1, 0),
      Placement('fan', 3, 2),
    ],
  ),
];

/// Reveals one misplaced gadget only. Applying a hint is a separate UI action;
/// opening a hint never changes the machine or advances the level.
Placement? nextHint(GameLevel level, List<Placement> current) {
  for (final answer in level.solution) {
    final placed = current.where((p) => p.gadgetId == answer.gadgetId);
    if (placed.isEmpty ||
        placed.first.socketIndex != answer.socketIndex ||
        placed.first.rotationIndex != answer.rotationIndex) {
      return answer;
    }
  }
  return null;
}
