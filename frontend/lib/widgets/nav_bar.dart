import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

// ======================= NAVIGASI BAWAH =======================

class AkNavBar extends StatelessWidget {
  final List<(IconData, String)> items;
  final int index;
  final ValueChanged<int> onTap;
  const AkNavBar(
      {super.key, required this.items, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
          color: c.surface, border: Border(top: BorderSide(color: c.border))),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  excludeSemantics: true,
                  label:
                      '${items[i].$2}, tab ${i + 1} dari ${items.length}${i == index ? ', dipilih' : ''}',
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 64,
                          height: 32,
                          decoration: BoxDecoration(
                              color: i == index ? c.primaryTint : Colors.transparent,
                              borderRadius: BorderRadius.circular(16)),
                          child: Icon(items[i].$1,
                              size: 24,
                              color: i == index ? c.primaryPressed : c.text2),
                        ),
                        const SizedBox(height: 4),
                        Text(items[i].$2,
                            textAlign: TextAlign.center,
                            style: context.tt.labelMedium?.copyWith(
                                fontWeight:
                                    i == index ? FontWeight.w700 : FontWeight.w500,
                                color: i == index ? c.text : c.text2)),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

