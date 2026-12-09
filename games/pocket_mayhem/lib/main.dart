import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/game_store.dart';
import 'game/game.dart';
import 'services/monetization/monetization_controller.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Fredoka', 'DMSans']) {
      yield LicenseEntryWithLineBreaks([
        font == 'DMSans' ? 'DM Sans' : font,
      ], await rootBundle.loadString('assets/fonts/$font-LICENSE.txt'));
    }
  });
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: MayhemColors.cream,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  final store = GameStore(prefs, dailyCatalog: dailyLevels);
  final monetization = MonetizationController();
  runApp(PocketMayhemApp(store: store, monetization: monetization));
  unawaited(store.migrateLegacyProgress());
  unawaited(monetization.initialize());
}

class PocketMayhemApp extends StatelessWidget {
  final GameStore store;
  final MonetizationController monetization;
  const PocketMayhemApp({
    super.key,
    required this.store,
    required this.monetization,
  });
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pocket Mayhem',
    theme: mayhemTheme(),
    home: HomeScreen(store: store, monetization: monetization),
  );
}
