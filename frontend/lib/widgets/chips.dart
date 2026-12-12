import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

class NeedChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;
  const NeedChip(
      {super.key,
      required this.label,
      this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = selected ? c.primaryPressed : c.text;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: '$label, filter${selected ? ', dipilih' : ''}',
      child: Center(
        child: Material(
          color: selected ? c.primaryTint : c.surface,
          shape: StadiumBorder(
              side: BorderSide(
                  color: selected ? c.primary : c.borderStrong,
                  width: selected ? 2 : 1.5)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (selected || icon != null) ...[
                  Icon(selected ? Icons.check : icon, size: 20, color: fg),
                  const SizedBox(width: 8),
                ],
                Text(label, style: context.tt.labelMedium?.copyWith(color: fg)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris chip horizontal (tinggi mengikuti skala teks).
class ChipRow extends StatelessWidget {
  final List<Widget> chips;
  const ChipRow(this.chips, {super.key});
  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return SizedBox(
      height: 48 * (scale > 1 ? scale : 1),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

class Segmented extends StatelessWidget {
  final List<String> options;
  final List<IconData>? icons;
  final int index;
  final ValueChanged<int> onChanged;
  const Segmented(
      {super.key,
      required this.options,
      this.icons,
      required this.index,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderStrong, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Row(children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                excludeSemantics: true,
                label: '${options[i]}${i == index ? ', dipilih' : ''}',
                child: InkWell(
                  onTap: () => onChanged(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: i == index
                        ? BoxDecoration(
                            color: c.primaryTint,
                            border: Border.all(color: c.primary, width: 2))
                        : null,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (i == index)
                        Icon(Icons.check, size: 18, color: c.primaryPressed)
                      else if (icons != null)
                        Icon(icons![i], size: 18, color: c.text2),
                      if (i == index || icons != null) const SizedBox(width: 6),
                      Flexible(
                        child: Text(options[i],
                            style: context.tt.labelLarge?.copyWith(
                                color: i == index ? c.primaryPressed : c.text)),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class RadioRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const RadioRow(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      excludeSemantics: true,
      label: label,
      child: Material(
        color: selected ? c.primaryTint : c.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color: selected ? c.primary : c.borderStrong,
                width: selected ? 2 : 1.5)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: selected ? c.primary : c.borderStrong),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(label,
                      style: selected ? context.tt.labelLarge : context.tt.bodyLarge)),
            ]),
          ),
        ),
      ),
    );
  }
}

