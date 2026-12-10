import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/app_services.dart';
import 'services/catalog.dart';
import 'services/game_feel.dart';
import 'services/monetization/monetization_controller.dart';
import 'services/progress.dart';
import 'ui/home_screen.dart';
import 'ui/palette.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Fredoka', 'DMSans']) {
      yield LicenseEntryWithLineBreaks([font == 'DMSans' ? 'DM Sans' : font], await rootBundle.loadString('assets/fonts/$font-LICENSE.txt'));
    }
  });
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: TT.paper,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  final catalog = await Catalog.load();
  final progress = Progress(prefs);
  final feel = GameFeel(progress);
  final monetization = MonetizationController(onPurchaseVerified: progress.grantPurchaseBonus);
  final services = AppServices(progress: progress, feel: feel, catalog: catalog, monetization: monetization);
  runApp(TidyTuckApp(services: services));
  unawaited(feel.init().then((_) => feel.syncMusic()));
  unawaited(monetization.initialize());
}

class TidyTuckApp extends StatefulWidget {
  const TidyTuckApp({super.key, required this.services});
  final AppServices services;

  @override
  State<TidyTuckApp> createState() => _TidyTuckAppState();
}

class _TidyTuckAppState extends State<TidyTuckApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.services.feel.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Tidy Tuck',
    theme: tidyTheme(),
    builder: (context, child) {
      // Respect large text, but keep the play screen usable.
      final mq = MediaQuery.of(context);
      return MediaQuery(data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)), child: child!);
    },
    home: HomeScreen(services: widget.services),
  );
}
