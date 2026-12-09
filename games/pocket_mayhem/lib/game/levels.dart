import 'model.dart';
import 'serialization.dart';
import 'generated_content.dart';

/// Stable authored campaign IDs 1–144. All content ships offline.
final List<GameLevel> levels = decodeLevels(campaignData);

/// Independent curated daily remixes, IDs 1001–1030; a 30-entry repeating catalog.
final List<GameLevel> dailyLevels = decodeLevels(dailyData);

/// Reveals one misplaced gadget without editing the arrangement.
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
