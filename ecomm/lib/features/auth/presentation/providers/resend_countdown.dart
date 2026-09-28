import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Délai serveur entre deux envois de code (`OTP_RESEND_COOLDOWN`).
const resendCooldownSeconds = 60;

/// Secondes restantes avant de pouvoir renvoyer un code, par email.
///
/// Démarre à [resendCooldownSeconds] : l'écran s'ouvre juste après un envoi.
class ResendCountdown extends AutoDisposeFamilyNotifier<int, String> {
  Timer? _timer;

  @override
  int build(String email) {
    ref.onDispose(() => _timer?.cancel());
    _start();
    return resendCooldownSeconds;
  }

  void restart() {
    state = resendCooldownSeconds;
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state <= 1) {
        timer.cancel();
        state = 0;
      } else {
        state = state - 1;
      }
    });
  }
}

final resendCountdownProvider = NotifierProvider.autoDispose
    .family<ResendCountdown, int, String>(ResendCountdown.new);
