import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';
import '../reports/report_card.dart';

// ======================= LAPORAN (ADMIN) =======================

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Laporan kerusakan', style: ctx.tt.headlineMedium),
                Text('${app.openReports} laporan terbuka',
                    style: ctx.tt.bodyMedium?.copyWith(color: ctx.c.text2)),
              ]),
            ),
            if (app.loadError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: InfoBanner(app.loadError!, icon: Icons.error_outline, error: true),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: app.refresh,
                child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: app.reports.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => ReportCard(
                  r: app.reports[i],
                  admin: true,
                  onTap: () => Navigator.of(ctx)
                      .pushNamed(AppRoutes.adminReport, arguments: app.reports[i]),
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

class AdminReportDetail extends StatefulWidget {
  final ReportItem report;
  const AdminReportDetail({super.key, required this.report});
  @override
  State<AdminReportDetail> createState() => _AdminReportDetailState();
}

class _AdminReportDetailState extends State<AdminReportDetail> {
  static const _opts = [
    (RStatus.diverifikasi, 'Diverifikasi'),
    (RStatus.diteruskan, 'Diteruskan ke pengelola'),
    (RStatus.selesai, 'Selesai'),
    (RStatus.ditolak, 'Ditolak'),
  ];
  late RStatus _s;
  final _note = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _s = widget.report.status == RStatus.dikirim ? RStatus.diverifikasi : widget.report.status;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String get _info => switch (_s) {
        RStatus.diverifikasi => 'Diverifikasi akan mengubah kondisi fasilitas menjadi Rusak di peta.',
        RStatus.diteruskan => 'Laporan diteruskan ke pengelola tempat untuk diperbaiki.',
        RStatus.selesai => 'Selesai akan mengembalikan kondisi fasilitas menjadi Baik di peta.',
        _ => 'Pelapor akan membaca catatanmu. Jelaskan alasan penolakan dengan sopan.',
      };

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      await app.updateReport(widget.report.id, _s, _note.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(context, e.message, error: true);
      return;
    }
    if (!mounted) return;
    toast(context, 'Status laporan disimpan.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final r = widget.report;
    return Scaffold(
      appBar: akAppBar(context, 'Laporan #${r.id}'),
      body: Column(children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                AkCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(r.facility, style: tt.titleMedium),
                          Text(r.place, style: tt.bodyMedium?.copyWith(color: c.text2)),
                        ]),
                      ),
                      const StatusBadge(BadgeKind.warn, 'Rusak'),
                    ]),
                    const SizedBox(height: 12),
                    Text(r.desc, style: tt.bodyLarge),
                    const SizedBox(height: 12),
                    Row(children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                            color: c.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                        child: Icon(Icons.landscape_outlined, color: c.text2),
                      ),
                      const SizedBox(width: 12),
                      Text('Dilaporkan ${r.by}\n${r.date}',
                          style: tt.bodyMedium?.copyWith(color: c.text2)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 24),
                Text('Ubah status laporan', style: tt.labelMedium),
                const SizedBox(height: 8),
                for (final o in _opts) ...[
                  RadioRow(label: o.$2, selected: _s == o.$1, onTap: () => setState(() => _s = o.$1)),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 8),
                InfoBanner(_info, icon: Icons.info_outline),
                const SizedBox(height: 16),
                AkField(
                    label: 'Catatan admin',
                    optional: true,
                    controller: _note,
                    maxLines: 3,
                    hint: 'Tambahkan catatan untuk pelapor'),
              ]),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.border))),
          child: SafeArea(
              top: false,
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AkButton('Simpan status', loading: _loading, onPressed: _save))),
        ),
      ]),
    );
  }
}

