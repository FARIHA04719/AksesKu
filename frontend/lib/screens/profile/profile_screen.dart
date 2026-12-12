import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= PROFIL =======================

class ProfileScreen extends StatelessWidget {
  final ValueChanged<int> onGoTab;
  const ProfileScreen({super.key, required this.onGoTab});

  Widget _row(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(icon, color: context.c.primary),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: context.tt.titleMedium?.copyWith(fontSize: 16))),
          Icon(Icons.chevron_right, color: context.c.text2),
        ]),
      ),
    );
  }

  String _initials() {
    final parts = app.name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((e) => e.isEmpty ? '' : e[0].toUpperCase()).join();
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Keluar dari akun?', style: ctx.tt.titleLarge),
        content: Text('Kamu perlu masuk lagi untuk menambah data.', style: ctx.tt.bodyLarge),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      app.logout();
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.login, (r) => false);
    }
  }

  void _help(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Bantuan & Panduan', style: ctx.tt.titleLarge),
        content: SingleChildScrollView(
          child: Text(
              '1. Cari tempat di peta atau lewat kolom pencarian.\n'
              '2. Ketuk ikon filter untuk memilih kebutuhan akses dan jenis fasilitas.\n'
              '3. Ketuk pin lalu ringkasan tempat untuk membuka detail.\n'
              '4. Lihat status tiap fasilitas: Baik, Rusak, atau Tidak ada.\n'
              '5. Tambah tempat atau fasilitas baru, atau laporkan yang rusak. Admin akan memeriksanya.\n'
              '6. Pantau laporanmu di tab Laporan.',
              style: ctx.tt.bodyLarge),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
      ),
    );
  }

  void _about(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Tentang AksesKu', style: ctx.tt.titleLarge),
        content: Text(
            'AksesKu adalah peta fasilitas ramah disabilitas yang diisi bersama penggunanya dan diverifikasi admin, supaya kamu tahu sebelum berangkat.\n\nVersi 1.0 (prototipe frontend, data dummy).',
            style: ctx.tt.bodyLarge),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) {
        final c = ctx.c;
        final tt = ctx.tt;
        final mode = switch (app.themeMode) {
          ThemeMode.light => 0,
          ThemeMode.system => 1,
          ThemeMode.dark => 2,
        };
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text('Profil', style: tt.headlineMedium),
              const SizedBox(height: 16),
              AkCard(
                child: Row(children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: c.primary,
                    child: Text(app.loggedIn ? _initials() : '?',
                        style: tt.titleMedium?.copyWith(color: c.onPrimary)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(app.loggedIn ? app.name : 'Tamu', style: tt.titleLarge),
                      Text(app.loggedIn ? app.email : 'Kamu belum masuk',
                          style: tt.bodyMedium?.copyWith(color: c.text2)),
                    ]),
                  ),
                ]),
              ),
              if (!app.loggedIn) ...[
                const SizedBox(height: 12),
                AkButton('Masuk',
                    onPressed: () => Navigator.of(ctx).pushNamed(AppRoutes.login)),
              ],
              if (!app.isAdmin) ...[
                const SizedBox(height: 12),
                AkCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(children: [
                    _row(ctx, Icons.flag_outlined, 'Laporan saya', () => onGoTab(2)),
                    Divider(height: 1, color: c.border),
                    _row(ctx, Icons.favorite_border, 'Tempat favorit', () => onGoTab(1)),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              AkCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Tampilan', style: tt.labelLarge),
                  const SizedBox(height: 12),
                  Segmented(
                    options: const ['Terang', 'Sistem', 'Gelap'],
                    index: mode,
                    onChanged: (i) => app.setTheme(
                        [ThemeMode.light, ThemeMode.system, ThemeMode.dark][i]),
                  ),
                  const SizedBox(height: 12),
                  Text('Ukuran huruf mengikuti pengaturan perangkatmu, sampai 200%.',
                      style: tt.bodyMedium?.copyWith(color: c.text2)),
                ]),
              ),
              const SizedBox(height: 12),
              AkCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(children: [
                  Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Row(children: [
                      Expanded(child: Text('Bahasa', style: tt.titleMedium?.copyWith(fontSize: 16))),
                      Text('Indonesia', style: tt.bodyLarge?.copyWith(color: c.text2)),
                    ]),
                  ),
                  Divider(height: 1, color: c.border),
                  _row(ctx, Icons.help_outline_rounded, 'Bantuan & Panduan', () => _help(ctx)),
                  Divider(height: 1, color: c.border),
                  _row(ctx, Icons.info_outline, 'Tentang AksesKu', () => _about(ctx)),
                ]),
              ),
              if (app.loggedIn) ...[
                const SizedBox(height: 16),
                AkButton('Keluar', kind: BtnKind.danger, onPressed: () => _logout(ctx)),
              ],
              const SizedBox(height: 16),
            ]),
          ),
        );
      },
    );
  }
}

