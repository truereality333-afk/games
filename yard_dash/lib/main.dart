import 'dart:async';

import 'package:flame/flame.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nes_ui/nes_ui.dart';
import 'package:provider/provider.dart';

import 'ads/ads_controller.dart';
import 'app_lifecycle/app_lifecycle.dart';
import 'audio/audio_controller.dart';
import 'config.dart';
import 'in_app_purchase/purchase_controller.dart';
import 'player_progress/player_progress.dart';
import 'router.dart';
import 'settings/settings.dart';
import 'style/palette.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Flame.device.setLandscape();
  await Flame.device.fullScreen();

  // Monetization: in-app purchase (remove ads) + AdMob.
  final purchaseController = PurchaseController();
  final adsController = AdsController(
    adsRemoved: purchaseController.adsRemoved,
  );
  unawaited(
    purchaseController.initialize().then((_) => adsController.initialize()),
  );

  runApp(
    YardDashApp(
      purchaseController: purchaseController,
      adsController: adsController,
    ),
  );
}

class YardDashApp extends StatelessWidget {
  const YardDashApp({super.key, this.purchaseController, this.adsController});

  /// Null in tests and on platforms without Google Play.
  final PurchaseController? purchaseController;
  final AdsController? adsController;

  @override
  Widget build(BuildContext context) {
    return AppLifecycleObserver(
      child: MultiProvider(
        providers: [
          Provider<AdsController?>.value(value: adsController),
          ChangeNotifierProvider<PurchaseController?>.value(
            value: purchaseController,
          ),
          Provider(create: (context) => Palette()),
          ChangeNotifierProvider(create: (context) => PlayerProgress()),
          Provider(create: (context) => SettingsController()),
          // Set up audio.
          ProxyProvider2<
            SettingsController,
            AppLifecycleStateNotifier,
            AudioController
          >(
            // Ensures that music starts immediately.
            lazy: false,
            create: (context) => AudioController(),
            update: (context, settings, lifecycleNotifier, audio) {
              audio!.attachDependencies(lifecycleNotifier, settings);
              return audio;
            },
            dispose: (context, audio) => audio.dispose(),
          ),
        ],
        child: Builder(
          builder: (context) {
            final palette = context.watch<Palette>();

            return MaterialApp.router(
              title: AppConfig.appName,
              debugShowCheckedModeBanner: false,
              theme: flutterNesTheme().copyWith(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: palette.seed.color,
                  surface: palette.backgroundMain.color,
                ),
                textTheme: GoogleFonts.pressStart2pTextTheme().apply(
                  bodyColor: palette.text.color,
                  displayColor: palette.text.color,
                ),
              ),
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
