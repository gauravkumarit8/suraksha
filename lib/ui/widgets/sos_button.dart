import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme.dart';
import '../l10n_x.dart';

/// Press-and-hold SOS button. A quick tap only shows a hint, so it cannot be
/// triggered by accident. TalkBack users get an explicit long-press action.
class SosButton extends StatelessWidget {
  const SosButton({super.key, required this.onActivated});
  final VoidCallback onActivated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void fire() {
      HapticFeedback.heavyImpact();
      onActivated();
    }

    return Semantics(
      button: true,
      label: '${l10n.sosButtonLabel}. ${l10n.sosHoldHint}',
      onLongPress: fire,
      child: ExcludeSemantics(
        child: GestureDetector(
          onLongPress: fire,
          onTap: () {
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(SnackBar(content: Text(l10n.sosHoldHint)));
          },
          child: Container(
            width: 210,
            height: 210,
            decoration: const BoxDecoration(
              color: SurakshaColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  blurRadius: 18,
                  spreadRadius: 2,
                  color: Color(0x55D32F2F),
                  offset: Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              l10n.sosButtonLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
