import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= ANTREAN VERIFIKASI =======================

class AdminQueueScreen extends StatelessWidget {
  const AdminQueueScreen({super.key});

  Widget _stat(BuildContext context, String n, String label) => Expanded(
        child: AkCard(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n, style: context.tt.headlineMedium),
            const SizedBox(height: 4),
            Text(label, style: context.tt.bodyMedium?.copyWith(color: context.c.text2)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) {
        final c = ctx.c;
        final tt = ctx.tt;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: app.refresh,
              child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Antrean verifikasi', style: tt.headlineMedium),
                    Text('Mode admin', style: tt.bodyMedium?.copyWith(color: c.text2)),
                  ]),
                ),
                const SizedBox(width: 8),
                StatusBadge(BadgeKind.pending, '${app.pending.length} menunggu'),
              ]),
              const SizedBox(height: 16),
              // IntrinsicHeight wajib: Row(stretch) di dalam ListView (tinggi tak terbatas) akan crash tanpa ini.
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _stat(ctx, '${app.pending.length}', 'Menunggu'),
                  const SizedBox(width: 8),
                  _stat(ctx, '${app.openReports}', 'Laporan terbuka'),
                  const SizedBox(width: 8),
                  _stat(ctx, '${app.verifiedCount}', 'Terverifikasi'),
                ]),
              ),
              const SizedBox(height: 16),
              if (app.loadError != null) ...[
                InfoBanner(app.loadError!, icon: Icons.error_outline, error: true),
                const SizedBox(height: 12),
              ],
              if (app.pending.isEmpty && app.loadError == null)
                const SizedBox(
                  height: 320,
                  child: EmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'Antrean kosong',
                      body: 'Semua data sudah diperiksa. Terima kasih!'),
                ),
              for (final p in app.pending.toList())
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AkCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        IconTile(iconFor(p.type)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p.type, style: tt.titleMedium),
                            Text(p.place, style: tt.bodyLarge),
                            Text('Oleh ${p.by} · ${p.date}',
                                style: tt.bodyMedium?.copyWith(color: c.text2)),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Text(p.desc, style: tt.bodyLarge),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                            child: AkButton('Tolak', kind: BtnKind.danger, onPressed: () async {
                          try {
                            await app.reject(p);
                            if (ctx.mounted) toast(ctx, 'Data ditolak.');
                          } on ApiException catch (e) {
                            if (ctx.mounted) toast(ctx, e.message, error: true);
                          }
                        })),
                        const SizedBox(width: 12),
                        Expanded(
                            child: AkButton('Setujui', icon: Icons.check, onPressed: () async {
                          try {
                            await app.approve(p);
                            if (ctx.mounted) toast(ctx, 'Data disetujui dan tampil di peta.');
                          } on ApiException catch (e) {
                            if (ctx.mounted) toast(ctx, e.message, error: true);
                          }
                        })),
                      ]),
                    ]),
                  ),
                ),
            ]),
            ),
          ),
        );
      },
    );
  }
}

