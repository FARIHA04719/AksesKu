import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

class BottomBar extends StatelessWidget {
  final Widget child;
  const BottomBar({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: context.c.surface,
            border: Border(top: BorderSide(color: context.c.border))),
        child: SafeArea(
            top: false, child: Padding(padding: const EdgeInsets.all(16), child: child)),
      );
}

