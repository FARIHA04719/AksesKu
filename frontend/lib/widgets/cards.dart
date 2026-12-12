import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

// ======================= KARTU, LENCANA, CHIP =======================

class AkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color, borderColor;
  const AkCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.color,
      this.borderColor});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? c.border),
        boxShadow: const [
          BoxShadow(color: Color(0x14173626), blurRadius: 2, offset: Offset(0, 1))
        ],
      ),
      child: child,
    );
  }
}

class IconTile extends StatelessWidget {
  final IconData icon;
  const IconTile(this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
            color: context.c.primaryTint,
            borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: context.c.primaryPressed),
      );
}

enum BadgeKind { verified, pending, ok, warn, err }

class StatusBadge extends StatelessWidget {
  final BadgeKind kind;
  final String label;
  final IconData? icon;
  const StatusBadge(this.kind, this.label, {super.key, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, fg, ic) = switch (kind) {
      BadgeKind.verified => (c.primaryTint, c.primaryPressed, Icons.verified_user_outlined),
      BadgeKind.pending => (c.pendBg, c.pend, Icons.schedule),
      BadgeKind.ok => (c.okBg, c.ok, Icons.check),
      BadgeKind.warn => (c.warnBg, c.warn, Icons.warning_amber),
      BadgeKind.err => (c.errBg, c.err, Icons.cancel_outlined),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        ExcludeSemantics(child: Icon(icon ?? ic, size: 16, color: fg)),
        const SizedBox(width: 6),
        Flexible(
            child: Text(label,
                style: context.tt.labelMedium?.copyWith(color: fg))),
      ]),
    );
  }
}

// ======================= BINTANG =======================

class StarRating extends StatelessWidget {
  final double value;
  final ValueChanged<int>? onChanged;
  const StarRating({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      label: 'Rating ${value.toStringAsFixed(0)} dari 5',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++)
          onChanged == null
              ? Icon(i <= value.round() ? Icons.star : Icons.star_border,
                  size: 18, color: i <= value.round() ? c.star : c.borderStrong)
              : IconButton(
                  tooltip: '$i bintang',
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  padding: EdgeInsets.zero,
                  onPressed: () => onChanged!(i),
                  icon: Icon(i <= value ? Icons.star : Icons.star_border,
                      size: 32, color: i <= value ? c.star : c.borderStrong),
                ),
      ]),
    );
  }
}

