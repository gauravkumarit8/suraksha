import 'package:flutter/material.dart';

import '../ui/screens/sos_screen.dart';

/// Lets non-UI code (e.g. the Safe Walk timeout) bring the SOS screen up.
class AppNavigator {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static void showSos() {
    if (SosScreen.isOpen) return;
    key.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => const SosScreen()),
    );
  }
}
