// lib/src/shared/ui/rounded_button.dart
import 'package:flutter/material.dart';

enum RoundedButtonStyle { primary, outline, ghost }

class RoundedButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final RoundedButtonStyle style;
  final bool fullWidth;
  final Widget? leading;

  const RoundedButton({
    required this.label,
    required this.onPressed,
    this.style = RoundedButtonStyle.primary,
    this.fullWidth = true,
    this.leading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).primaryColor;
    if (style == RoundedButtonStyle.primary) {
      return SizedBox(
        width: fullWidth ? double.infinity : null,
        child: ElevatedButton.icon(
          icon: leading ?? const SizedBox.shrink(),
          label: Text(label),
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
    } else if (style == RoundedButtonStyle.outline) {
      return SizedBox(
        width: fullWidth ? double.infinity : null,
        child: OutlinedButton(
          onPressed: onPressed,
          child: Text(label),
          style: OutlinedButton.styleFrom(
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: color.withOpacity(0.12)),
          ),
        ),
      );
    }
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}