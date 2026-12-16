import 'package:flutter/material.dart';

/// Card with the PRD's ~16 px corner radius.
class SurakshaCard extends StatelessWidget {
  const SurakshaCard({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return Card(
      shape: shape,
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: const EdgeInsets.all(16), child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
    );
  }
}
