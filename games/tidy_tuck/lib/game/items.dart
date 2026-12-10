import 'shapes.dart';

/// One kind of everyday object. Its [rows] are the footprint at rotation 0,
/// which is also how its artwork is drawn (`assets/items/<id>.png`).
class ItemKind {
  const ItemKind(
    this.id,
    this.name,
    this.rows, {
    required this.tint,
    this.upright = false,
  });

  final String id;
  final String name;
  final List<String> rows;

  /// Felt footprint colour (ARGB) drawn beneath the artwork.
  final int tint;

  /// "This way up": only rotation 0 is ever allowed.
  final bool upright;

  Shape get shape => shapeOf(id);
  Orientations get orientations => orientationsOf(id);

  /// Rotations a player may use for this kind.
  List<int> get allowedRotations => upright ? const [0] : const [0, 1, 2, 3];
}

// Footprint tints: soft, distinct, readable on sage felt.
const _cream = 0xFFF6EBD3;
const _peach = 0xFFF8D2B8;
const _rose = 0xFFF5C4C0;
const _butter = 0xFFF7E3A1;
const _mint = 0xFFCDE9D9;
const _sky = 0xFFC9DFF0;
const _lilac = 0xFFDCD2EE;
const _sand = 0xFFEBD9BD;
const _coral = 0xFFF2B4A2;
const _leaf = 0xFFD6E6B5;

const List<ItemKind> itemKinds = [
  // Kitchen drawer
  ItemKind('spoon', 'Spoon', ['###'], tint: _sky),
  ItemKind('fork', 'Fork', ['###'], tint: _lilac),
  ItemKind('knife', 'Butter knife', ['####'], tint: _cream),
  ItemKind('whisk', 'Whisk', ['###'], tint: _butter),
  ItemKind('rolling_pin', 'Rolling pin', ['####'], tint: _sand),
  ItemKind('spatula', 'Spatula', ['#..', '###'], tint: _coral),
  ItemKind('ladle', 'Ladle', ['..#', '###'], tint: _mint),
  ItemKind('cookie', 'Cookie', ['#'], tint: _sand),
  ItemKind('peeler', 'Peeler', ['##'], tint: _leaf),
  ItemKind('oven_mitt', 'Oven mitt', ['##', '##', '#.'], tint: _rose),
  ItemKind('cutting_board', 'Cutting board', ['###', '###'], tint: _sand),
  ItemKind('egg', 'Egg', ['#'], tint: _cream),
  // Pencil case
  ItemKind('pencil', 'Pencil', ['####'], tint: _butter),
  ItemKind('crayon', 'Crayon', ['###'], tint: _coral),
  ItemKind('eraser', 'Eraser', ['##'], tint: _rose),
  ItemKind('sharpener', 'Sharpener', ['#'], tint: _sky),
  ItemKind('ruler', 'Ruler', ['#####'], tint: _butter),
  ItemKind('set_square', 'Set square', ['#..', '#..', '###'], tint: _mint),
  ItemKind('sticky_notes', 'Sticky notes', ['##', '##'], tint: _butter),
  ItemKind('glue_stick', 'Glue stick', ['###'], tint: _lilac),
  ItemKind('marker', 'Marker', ['###'], tint: _mint),
  ItemKind('scissors', 'Scissors', ['###', '.#.'], tint: _sky),
  ItemKind('notebook', 'Notebook', ['###', '###'], tint: _lilac),
  ItemKind('paper_clip', 'Paper clip', ['##'], tint: _cream),
  // Lunchbox
  ItemKind('sandwich', 'Sandwich', ['##', '##'], tint: _sand),
  ItemKind('juice_box', 'Juice box', ['#', '#'], tint: _leaf, upright: true),
  ItemKind('bottle', 'Water bottle', ['#', '#', '#'], tint: _sky, upright: true),
  ItemKind('apple', 'Apple', ['#'], tint: _rose),
  ItemKind('banana', 'Banana', ['..#', '###'], tint: _butter),
  ItemKind('carrot', 'Carrot', ['###'], tint: _peach),
  ItemKind('cupcake', 'Cupcake', ['#'], tint: _rose, upright: true),
  ItemKind('grapes', 'Grapes', ['#.', '##'], tint: _lilac),
  ItemKind('cheese', 'Cheese', ['###', '.#.'], tint: _butter),
  ItemKind('chocolate', 'Chocolate bar', ['###', '###'], tint: _sand),
  ItemKind('sushi', 'Sushi', ['##'], tint: _cream),
  ItemKind('yogurt', 'Yogurt pot', ['#'], tint: _sky, upright: true),
  ItemKind('onigiri', 'Rice ball', ['#'], tint: _mint, upright: true),
  // Sewing tin
  ItemKind('button', 'Button', ['#'], tint: _coral),
  ItemKind('spool', 'Thread spool', ['#', '#'], tint: _sky, upright: true),
  ItemKind('sewing_scissors', 'Sewing scissors', ['###', '.#.'], tint: _rose),
  ItemKind('thimble', 'Thimble', ['#'], tint: _sand, upright: true),
  ItemKind('tape_measure', 'Sewing tape', ['#'], tint: _butter),
  ItemKind('yarn', 'Ball of yarn', ['##', '##'], tint: _lilac),
  ItemKind('pin_cushion', 'Pin cushion', ['#'], tint: _rose, upright: true),
  ItemKind('needle', 'Needle', ['###'], tint: _cream),
  ItemKind('fabric_roll', 'Fabric roll', ['####'], tint: _mint),
  ItemKind('zip', 'Zip', ['#..', '###'], tint: _peach),
  // Toy chest
  ItemKind('block', 'Toy block', ['#'], tint: _butter),
  ItemKind('domino', 'Domino', ['##'], tint: _cream),
  ItemKind('toy_car', 'Toy car', ['##'], tint: _coral),
  ItemKind('duck', 'Rubber duck', ['#.', '##'], tint: _butter),
  ItemKind('duckling', 'Duckling', ['#'], tint: _butter),
  ItemKind('train', 'Toy train', ['####'], tint: _sky),
  ItemKind('rocket', 'Rocket', ['.#.', '###'], tint: _lilac),
  ItemKind('teddy', 'Teddy bear', ['##', '##', '.#'], tint: _sand),
  ItemKind('caterpillar', 'Caterpillar', ['.##', '##.'], tint: _leaf),
  ItemKind('yoyo', 'Yo-yo', ['#'], tint: _rose),
  // Toolbox
  ItemKind('hammer', 'Hammer', ['###', '.#.', '.#.'], tint: _sand),
  ItemKind('wrench', 'Wrench', ['#..', '###'], tint: _sky),
  ItemKind('screwdriver', 'Screwdriver', ['####'], tint: _coral),
  ItemKind('magnet', 'Magnet', ['#.#', '###'], tint: _rose),
  ItemKind('nut', 'Nut', ['#'], tint: _cream),
  ItemKind('bolt', 'Bolt', ['##'], tint: _lilac),
  ItemKind('saw', 'Saw', ['#...', '####'], tint: _butter),
  ItemKind('level', 'Spirit level', ['#####'], tint: _leaf),
  ItemKind('paint_brush', 'Paint brush', ['###'], tint: _peach),
  ItemKind('tape_box', 'Tape measure', ['##', '##'], tint: _butter),
  // Suitcase
  ItemKind('sock_left', 'Left sock', ['#..', '###'], tint: _coral),
  ItemKind('sock_right', 'Right sock', ['..#', '###'], tint: _coral),
  ItemKind('shirt', 'Folded shirt', ['###', '###'], tint: _sky),
  ItemKind('jeans', 'Jeans', ['###', '#.#'], tint: _sky),
  ItemKind('sunglasses', 'Sunglasses', ['##'], tint: _lilac),
  ItemKind('toothbrush', 'Toothbrush', ['###'], tint: _mint),
  ItemKind('book', 'Book', ['##', '##'], tint: _rose),
  ItemKind('towel', 'Rolled towel', ['####'], tint: _peach),
  ItemKind('flipflop_left', 'Left flip-flop', ['#', '#'], tint: _leaf),
  ItemKind('flipflop_right', 'Right flip-flop', ['#', '#'], tint: _leaf),
  ItemKind('cap', 'Cap', ['###', '.#.'], tint: _butter),
  // Picnic basket
  ItemKind('watermelon', 'Watermelon slice', ['###', '.#.'], tint: _rose),
  ItemKind('baguette', 'Baguette', ['####'], tint: _sand),
  ItemKind('thermos', 'Flask', ['#', '#'], tint: _coral, upright: true),
  ItemKind('strawberry', 'Strawberry', ['#'], tint: _rose),
  ItemKind('lemonade', 'Lemonade', ['#', '#'], tint: _butter, upright: true),
  ItemKind('plate', 'Plates', ['##', '##'], tint: _cream),
  ItemKind('blanket', 'Picnic blanket', ['###', '###'], tint: _coral),
  ItemKind('corn', 'Corn', ['###'], tint: _butter),
];

final Map<String, ItemKind> itemById = {for (final k in itemKinds) k.id: k};

final Map<String, Shape> _shapes = {};
final Map<String, Orientations> _orientations = {};

Shape shapeOf(String kindId) =>
    _shapes.putIfAbsent(kindId, () => Shape.parse(itemById[kindId]!.rows));

Orientations orientationsOf(String kindId) =>
    _orientations.putIfAbsent(kindId, () => Orientations(shapeOf(kindId)));

/// Matching pairs that must touch (share an edge) when tucked.
const List<(String, String)> pairKinds = [
  ('sock_left', 'sock_right'),
  ('duck', 'duckling'),
  ('flipflop_left', 'flipflop_right'),
];
