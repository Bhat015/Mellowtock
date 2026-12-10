/// The eight rooms of the campaign. Room order, ids and box counts are a
/// save-compatibility contract: never renumber shipped rooms.
class RoomDef {
  const RoomDef({
    required this.index,
    required this.id,
    required this.name,
    required this.blurb,
    required this.kinds,
    required this.teach,
    required this.teachTitle,
    required this.teachText,
    this.pairs = const [],
  });

  final int index;
  final String id;
  final String name;
  final String blurb;
  final List<String> kinds;
  final List<(String, String)> pairs;

  /// Rule introduced in this room, shown on its first box.
  final String teach;
  final String teachTitle;
  final String teachText;
}

const int boxesPerRoom = 20;

/// Boxes needed in a room to open the next one.
const int unlockThreshold = 14;

const List<RoomDef> rooms = [
  RoomDef(
    index: 0,
    id: 'kitchen',
    name: 'Kitchen Drawer',
    blurb: 'Spoons, whisks and one very proud cookie.',
    kinds: ['spoon', 'fork', 'knife', 'whisk', 'rolling_pin', 'spatula', 'ladle', 'cookie', 'peeler', 'oven_mitt', 'cutting_board', 'egg'],
    teach: 'turn',
    teachTitle: 'Drag and turn',
    teachText: 'Drag things into the drawer. Tap one to turn it. Fill every gap!',
  ),
  RoomDef(
    index: 1,
    id: 'pencil',
    name: 'Pencil Case',
    blurb: 'Pencils, crayons and a ruler that will not budge.',
    kinds: ['pencil', 'crayon', 'eraser', 'sharpener', 'ruler', 'set_square', 'sticky_notes', 'glue_stick', 'marker', 'scissors', 'notebook', 'paper_clip'],
    teach: 'fixed',
    teachTitle: 'Stuck in place',
    teachText: 'Things with a pin are glued down. Pack around them.',
  ),
  RoomDef(
    index: 2,
    id: 'lunch',
    name: 'Lunchbox',
    blurb: 'Sandwiches, snacks and drinks that must stay upright.',
    kinds: ['sandwich', 'juice_box', 'bottle', 'apple', 'banana', 'carrot', 'cupcake', 'grapes', 'cheese', 'chocolate', 'sushi', 'yogurt', 'onigiri'],
    teach: 'upright',
    teachTitle: 'This way up',
    teachText: 'Drinks with an arrow tag cannot be turned. Keep them standing.',
  ),
  RoomDef(
    index: 3,
    id: 'sewing',
    name: 'Sewing Tin',
    blurb: 'Buttons and spools in round tins and heart boxes.',
    kinds: ['button', 'spool', 'sewing_scissors', 'thimble', 'tape_measure', 'yarn', 'pin_cushion', 'needle', 'fabric_roll', 'zip'],
    teach: 'shapes',
    teachTitle: 'Odd little boxes',
    teachText: 'Not every box is square. Round tins and hearts fit things too.',
  ),
  RoomDef(
    index: 4,
    id: 'toys',
    name: 'Toy Chest',
    blurb: 'Blocks, trains and two ducks who hate being apart.',
    kinds: ['block', 'domino', 'toy_car', 'train', 'rocket', 'teddy', 'caterpillar', 'yoyo'],
    pairs: [('duck', 'duckling')],
    teach: 'pairs',
    teachTitle: 'Best friends',
    teachText: 'Things joined by a dotted thread must touch each other.',
  ),
  RoomDef(
    index: 5,
    id: 'tools',
    name: 'Toolbox',
    blurb: 'Every tool has its own coloured spot.',
    kinds: ['hammer', 'wrench', 'screwdriver', 'magnet', 'nut', 'bolt', 'saw', 'level', 'paint_brush', 'tape_box'],
    teach: 'zones',
    teachTitle: 'Colour spots',
    teachText: 'Each thing goes on felt of its own colour and pattern.',
  ),
  RoomDef(
    index: 6,
    id: 'suitcase',
    name: 'Suitcase',
    blurb: 'Holiday packing, with socks that come in pairs.',
    kinds: ['shirt', 'jeans', 'sunglasses', 'toothbrush', 'book', 'towel', 'cap'],
    pairs: [('sock_left', 'sock_right'), ('flipflop_left', 'flipflop_right')],
    teach: 'mix',
    teachTitle: 'All together',
    teachText: 'Everything you have learned, packed into one suitcase.',
  ),
  RoomDef(
    index: 7,
    id: 'picnic',
    name: 'Picnic Basket',
    blurb: 'The grand finale. Pack the perfect picnic.',
    kinds: ['watermelon', 'baguette', 'thermos', 'strawberry', 'lemonade', 'plate', 'blanket', 'corn', 'cheese', 'grapes', 'sandwich', 'cupcake'],
    teach: 'finale',
    teachTitle: 'Grand finale',
    teachText: 'The trickiest boxes in the house. Take your time.',
  ),
];
