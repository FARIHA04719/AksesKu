import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/router.dart';
import '../state/app_state.dart';

import 'widgets.dart';

/// Dipanggil sebelum aksi yang butuh akun (favorit, lapor, tambah, ulasan).
Future<bool> ensureLogin(BuildContext context) async {
  if (app.loggedIn) return true;
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: ctx.c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Masuk dulu ya', style: ctx.tt.titleLarge),
      content: Text(
          'Kamu perlu masuk untuk menambah data, melapor, dan menyimpan favorit.',
          style: ctx.tt.bodyLarge),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true), child: const Text('Masuk')),
      ],
    ),
  );
  if (go == true && context.mounted) {
    Navigator.of(context).pushNamed(AppRoutes.login);
  }
  return false;
}
