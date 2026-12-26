import 'package:flutter/material.dart';
import '../core/theme.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final bool elevated;

  const PremiumCard({super.key, required this.child, this.elevated = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: S.surface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: S.border(context)),
        boxShadow: elevated ? S.shadowMd(context) : S.shadowSm(context),
      ),
      child: child,
    );
  }
}
