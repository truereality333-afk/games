import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../ads/ads_controller.dart';

/// Leaves the play screen after a run, showing a (frequency-capped)
/// interstitial first when one is due.
void goAfterRun(BuildContext context, String location) {
  final router = GoRouter.of(context);
  // A unique query makes "Run again" build a fresh game even when the
  // level route itself is unchanged.
  if (location.startsWith('/play/session/')) {
    location = '$location?run=${DateTime.now().millisecondsSinceEpoch}';
  }
  final ads = context.read<AdsController?>();
  if (ads == null) {
    router.go(location);
    return;
  }
  ads.onRunFinished(onDone: () => router.go(location));
}
