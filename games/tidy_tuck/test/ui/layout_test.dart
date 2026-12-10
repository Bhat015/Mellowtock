import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tidy_tuck/game/game.dart';
import 'package:tidy_tuck/ui/puzzle/geometry.dart';

void main() {
  final campaign = parseCampaign(File('assets/levels/campaign.json').readAsStringSync());

  List<TrayItem> itemsFor(Level l) => [
    for (final p in l.pieces)
      () {
        final o = orientationsOf(p.kind)[p.upright ? 0 : p.startRot % 4];
        return TrayItem(p.id, o.width, o.height);
      }(),
  ];

  test('every campaign tray fits a small phone without overlaps', () {
    // Roughly the tray area of a 360 x 740 dp phone with the largest box.
    const area = Rect.fromLTWH(26, 420, 308, 190);
    var smallest = double.infinity;
    for (final l in campaign) {
      final items = itemsFor(l);
      final cell = fitTrayCell(items, area, 40);
      final layout = flowTray(items, cell, area);
      expect(layout.height, lessThanOrEqualTo(area.height + .01), reason: l.id);
      final rects = layout.rects.values.toList();
      for (final r in rects) {
        expect(area.inflate(.01).contains(r.topLeft) && area.inflate(.01).contains(r.bottomRight), isTrue, reason: l.id);
      }
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(rects[i].deflate(.5).overlaps(rects[j].deflate(.5)), isFalse, reason: l.id);
        }
      }
      if (cell < smallest) smallest = cell;
    }
    // Small items must stay recognisable.
    expect(smallest, greaterThanOrEqualTo(15));
  });

  test('a slightly sloppy drop snaps to the nearest legal spot', () {
    final l = campaign.first;
    final board = BoardState(l);
    final target = l.solution.first;
    board.setRotation(target.pieceId, target.rot);
    final anchor = snapAnchor(board, target.pieceId, Offset(target.x + .35, target.y - .3));
    expect(anchor, (target.x, target.y));
    // Far away from any square: no snap.
    expect(snapAnchor(board, target.pieceId, const Offset(30, 30)), isNull);
  });

  test('box geometry maps squares to the screen and back', () {
    final g = BoxGeometry(campaign.first, 50, const Offset(10, 20));
    expect(g.cellRect(1, 2), const Rect.fromLTWH(60, 120, 50, 50));
    expect(g.toGrid(const Offset(85, 145)), const Offset(1.5, 2.5));
    expect(g.outer.left, 10 - 15);
  });
}
