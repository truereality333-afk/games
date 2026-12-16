import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../ads/ads_controller.dart';
import '../config.dart';
import '../in_app_purchase/purchase_controller.dart';
import '../player_progress/player_progress.dart';
import '../style/palette.dart';
import '../style/wobbly_button.dart';
import 'custom_name_dialog.dart';
import 'settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _gap = SizedBox(height: 24);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final palette = context.watch<Palette>();

    return Scaffold(
      backgroundColor: palette.backgroundSettings.color,
      body: Center(
        child: Column(
          children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  children: [
                    _gap,
                    const Text(
                      'Settings',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Press Start 2P',
                        fontSize: 30,
                        height: 1,
                      ),
                    ),
                    _gap,
                    const _NameChangeLine('Name'),
                    ValueListenableBuilder<bool>(
                      valueListenable: settings.soundsOn,
                      builder: (context, soundsOn, child) => _SettingsLine(
                        'Sound FX',
                        Icon(soundsOn ? Icons.graphic_eq : Icons.volume_off),
                        onSelected: () => settings.toggleSoundsOn(),
                      ),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: settings.musicOn,
                      builder: (context, musicOn, child) => _SettingsLine(
                        'Music',
                        Icon(musicOn ? Icons.music_note : Icons.music_off),
                        onSelected: () => settings.toggleMusicOn(),
                      ),
                    ),
                    if (AdsController.platformSupported)
                      const _RemoveAdsLine(),
                    if (AdsController.platformSupported)
                      _SettingsLine(
                        'Restore purchases',
                        const Icon(Icons.restore),
                        onSelected: () {
                          context.read<PurchaseController?>()
                              ?.restorePurchases();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Checking Google Play...'),
                            ),
                          );
                        },
                      ),
                    _SettingsLine(
                      'Reset progress',
                      const Icon(Icons.delete),
                      onSelected: () {
                        context.read<PlayerProgress>().reset();

                        final messenger = ScaffoldMessenger.of(context);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Player progress has been reset.'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const Text(
              'Support: ${AppConfig.supportEmail}',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            WobblyButton(
              onPressed: () {
                GoRouter.of(context).pop();
              },
              child: const Text('Back'),
            ),
            _gap,
          ],
        ),
      ),
    );
  }
}

class _RemoveAdsLine extends StatelessWidget {
  const _RemoveAdsLine();

  @override
  Widget build(BuildContext context) {
    final purchases = context.watch<PurchaseController?>();
    if (purchases == null) return const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: purchases.adsRemoved,
      builder: (context, removed, _) {
        if (removed) {
          return const _SettingsLine('Ads removed - thanks!', Icon(Icons.check));
        }
        final price = purchases.price;
        final pending = purchases.status == PurchaseStatusUi.pending;
        return _SettingsLine(
          pending
              ? 'Remove ads...'
              : price == null
              ? 'Remove ads'
              : 'Remove ads ($price)',
          const Icon(Icons.block),
          onSelected: pending
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await purchases.buyRemoveAds();
                  if (purchases.status == PurchaseStatusUi.error &&
                      purchases.lastError != null) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(purchases.lastError!)),
                    );
                  }
                },
        );
      },
    );
  }
}

class _NameChangeLine extends StatelessWidget {
  final String title;

  const _NameChangeLine(this.title);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return InkResponse(
      highlightShape: BoxShape.rectangle,
      onTap: () => showCustomNameDialog(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Press Start 2P',
                fontSize: 20,
              ),
            ),
            const Spacer(),
            ValueListenableBuilder(
              valueListenable: settings.playerName,
              builder: (context, name, child) => Text(
                '‘$name’',
                style: const TextStyle(
                  fontFamily: 'Press Start 2P',
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsLine extends StatelessWidget {
  final String title;

  final Widget icon;

  final VoidCallback? onSelected;

  const _SettingsLine(this.title, this.icon, {this.onSelected});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      highlightShape: BoxShape.rectangle,
      onTap: onSelected,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Press Start 2P',
                  fontSize: 20,
                ),
              ),
            ),
            icon,
          ],
        ),
      ),
    );
  }
}
