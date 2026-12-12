import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

// ======================= TOAST & APPBAR =======================

void toast(BuildContext context, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    duration: const Duration(seconds: 5),
    margin: const EdgeInsets.all(16),
    content: Row(children: [
      Icon(error ? Icons.error_outline : Icons.check_circle_outline,
          color: error ? const Color(0xFFFF9C94) : const Color(0xFF6BD39A)),
      const SizedBox(width: 12),
      Expanded(child: Text(msg)),
    ]),
  ));
}

PreferredSizeWidget akAppBar(BuildContext context, String title) => AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 56,
      backgroundColor: context.c.surface,
      shape: Border(bottom: BorderSide(color: context.c.border)),
      leading: IconButton(
        tooltip: 'Kembali',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.maybePop(context),
      ),
      titleSpacing: 0,
      title: Text(title, style: context.tt.titleLarge),
    );

// ======================= EMPTY STATE =======================

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, body;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.body,
      this.action,
      this.onAction});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: c.primaryTint, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: c.primary)),
          const SizedBox(height: 24),
          Text(title, style: context.tt.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body,
              style: context.tt.bodyLarge?.copyWith(color: c.text2),
              textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 24),
            AkButton(action!, onPressed: onAction),
          ],
        ]),
      ),
    );
  }
}

