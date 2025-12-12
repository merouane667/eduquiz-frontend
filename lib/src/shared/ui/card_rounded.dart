// lib/src/shared/ui/card_rounded.dart
import 'package:flutter/material.dart';

class CardRounded extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const CardRounded({required this.child, this.padding = const EdgeInsets.all(16), super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      child: Padding(padding: padding, child: child),
    );
  }
}