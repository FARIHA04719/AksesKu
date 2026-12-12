import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

// ======================= TOMBOL =======================

enum BtnKind { primary, outline, text, danger }

class AkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final BtnKind kind;
  final bool loading;
  final bool expand;

  const AkButton(this.label,
      {super.key,
      this.onPressed,
      this.icon,
      this.kind = BtnKind.primary,
      this.loading = false,
      this.expand = true});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final minSize = Size(expand ? double.infinity : 48, 52);
    final fg = switch (kind) {
      BtnKind.primary => c.onPrimary,
      BtnKind.danger => c.err,
      _ => c.primary,
    };
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
        else if (icon != null)
          Icon(icon, size: 20),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
            child: Text(loading ? 'Mengirim' : label,
                textAlign: TextAlign.center,
                style: context.tt.labelLarge?.copyWith(color: fg))),
      ],
    );
    final action = loading ? () {} : onPressed;
    const pad = EdgeInsets.symmetric(horizontal: 24);
    switch (kind) {
      case BtnKind.primary:
        return FilledButton(
          onPressed: action,
          style: FilledButton.styleFrom(
            backgroundColor: c.primary,
            foregroundColor: c.onPrimary,
            disabledBackgroundColor: c.surfaceAlt,
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          child: child,
        );
      case BtnKind.outline:
      case BtnKind.danger:
        final col = kind == BtnKind.danger ? c.err : c.primary;
        return OutlinedButton(
          onPressed: action,
          style: OutlinedButton.styleFrom(
            foregroundColor: col,
            side: BorderSide(
                color: kind == BtnKind.danger ? c.err : c.borderStrong,
                width: 1.5),
            minimumSize: minSize,
            padding: pad,
            shape: shape,
          ),
          child: child,
        );
      case BtnKind.text:
        return TextButton(
          onPressed: action,
          style: TextButton.styleFrom(
              foregroundColor: c.primary,
              minimumSize: const Size(48, 48),
              shape: shape),
          child: child,
        );
    }
  }
}

