import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';
import 'report_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _f = 0;
  static const _filters = ['Semua', 'Menunggu', 'Diproses', 'Selesai'];

  bool _match(ReportItem r) => switch (_f) {
        1 => r.status == RStatus.dikirim,
        2 => r.status == RStatus.diverifikasi || r.status == RStatus.diteruskan,
        3 => r.status == RStatus.selesai,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) {
        final list = app.myReports.where(_match).toList();
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text('Laporan saya', style: ctx.tt.headlineMedium)),
              if (app.loggedIn)
                ChipRow([
                  for (var i = 0; i < _filters.length; i++)
                    NeedChip(label: _filters[i], selected: _f == i, onTap: () => setState(() => _f = i)),
                ]),
              const SizedBox(height: 8),
              Expanded(
                child: !app.loggedIn
                    ? EmptyState(
                        icon: Icons.lock_outline,
                        title: 'Masuk untuk melihat laporan',
                        body: 'Laporan yang kamu kirim dan statusnya akan muncul di sini.',
                        action: 'Masuk',
                        onAction: () => Navigator.of(ctx).pushNamed(AppRoutes.login))
                    : list.isEmpty
                    ? EmptyState(
                        icon: Icons.flag_outlined,
                        title: 'Belum ada laporan',
                        body: 'Menemukan fasilitas yang rusak? Laporkan lewat halaman tempatnya.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) =>
                            ReportCard(r: list[i], onTap: () => showTimeline(ctx, list[i])),
                      ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

