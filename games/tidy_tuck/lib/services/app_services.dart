import 'catalog.dart';
import 'game_feel.dart';
import 'monetization/monetization_controller.dart';
import 'progress.dart';

/// The long-lived services every screen uses.
class AppServices {
  const AppServices({
    required this.progress,
    required this.feel,
    required this.catalog,
    required this.monetization,
  });

  final Progress progress;
  final GameFeel feel;
  final Catalog catalog;
  final MonetizationController monetization;
}
