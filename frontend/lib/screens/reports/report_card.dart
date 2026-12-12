import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/widgets.dart';

// ======================= LAPORAN =======================

(BadgeKind, String, IconData?) statusInfo(RStatus s) => switch (s) {
      RStatus.dikirim => (BadgeKind.pending, 'Menunggu', null),
      RStatus.diverifikasi => (BadgeKind.pending, 'Diverifikasi', Icons.verified_user_outlined),
      RStatus.diteruskan => (BadgeKind.pending, 'Diteruskan', Icons.arrow_forward),
      RStatus.selesai => (BadgeKind.ok, 'Selesai', null),
      RStatus.ditolak => (BadgeKind.err, 'Ditolak', null),
    };

int stepOf(RStatus s) => switch (s) {
      RStatus.dikirim => 1,
      RStatus.diverifikasi => 2,
      RStatus.diteruskan => 3,
      RStatus.selesai => 4,
      RStatus.ditolak => 0,
    };

class ReportCard extends StatelessWidget {
  final ReportItem r;
  final VoidCallback onTap;
  final bool admin;
  const ReportCard({super.key, required this.r, required this.onTap, this.admin = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final (kind, label, icon) = statusInfo(r.status);
    final step = stepOf(r.status);
    final rejected = r.status == RStatus.ditolak;
    final captions = {
      1: 'Langkah 1 dari 4 · menunggu verifikasi admin',
      2: 'Langkah 2 dari 4 · sudah dicek admin',
      3: 'Langkah 3 dari 4 · menunggu perbaikan pengelola',
    };
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: rejected ? c.err : c.border, width: rejected ? 1.5 : 1)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(r.facility, style: tt.titleMedium)),
              const SizedBox(width: 8),
              StatusBadge(kind, label, icon: icon),
            ]),
            const SizedBox(height: 4),
            Text('${r.place} · ${r.date}${admin ? ' · Oleh ${r.by}' : ''}',
                style: tt.bodyMedium?.copyWith(color: c.text2)),
            const SizedBox(height: 8),
            if (!rejected) Text(r.desc, style: tt.bodyLarge),
            if (rejected && r.note != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: c.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: 'Catatan admin: ',
                      style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                  TextSpan(text: r.note, style: tt.bodyLarge),
                ])),
              ),
            if (step >= 1 && step <= 3) ...[
              const SizedBox(height: 12),
              Row(children: [
                for (var i = 0; i < 4; i++)
                  Expanded(
                    child: Container(
                      height: 6,
                      margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                      decoration: BoxDecoration(
                          color: i < step ? c.primary : c.border,
                          borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(captions[step]!, style: tt.bodySmall?.copyWith(color: c.text2)),
            ],
            if (step == 4) ...[
              const SizedBox(height: 8),
              Text('Sudah diperbaiki. Kondisi fasilitas kembali Baik.',
                  style: tt.bodySmall?.copyWith(color: c.text2)),
            ],
          ]),
        ),
      ),
    );
  }
}

class StatusTimeline extends StatelessWidget {
  final RStatus status;
  const StatusTimeline({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final step = stepOf(status);
    final rejected = status == RStatus.ditolak;
    final steps = rejected
        ? const [('Dikirim', 'Laporan kamu diterima.'), ('Ditolak', 'Admin menolak laporan ini. Lihat catatan admin.')]
        : const [
            ('Dikirim', 'Laporan kamu diterima.'),
            ('Diverifikasi', 'Admin memastikan fasilitas rusak.'),
            ('Diteruskan ke pengelola', 'Menunggu perbaikan dari pengelola tempat.'),
            ('Selesai', 'Kamu akan mendapat pemberitahuan.'),
          ];
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 24,
              child: Column(children: [
                _dot(c, i, step, rejected),
                if (i < steps.length - 1)
                  Expanded(child: Container(width: 2, color: c.border)),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(steps[i].$1,
                      style: (i + 1 <= step || (rejected && i == 1)) ? tt.labelLarge : tt.bodyLarge),
                  Text(steps[i].$2, style: tt.bodyMedium?.copyWith(color: c.text2)),
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }

  Widget _dot(Pal c, int i, int step, bool rejected) {
    if (rejected && i == 1) {
      return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: c.errBg, shape: BoxShape.circle, border: Border.all(color: c.err)),
          child: Icon(Icons.close, size: 16, color: c.err));
    }
    final done = rejected ? i == 0 : (i + 1 < step || step == 4);
    final current = !rejected && i + 1 == step && step != 4;
    if (done) {
      return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
          child: Icon(Icons.check, size: 16, color: c.onPrimary));
    }
    return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
            color: c.surface,
            shape: BoxShape.circle,
            border: Border.all(color: current ? c.primary : c.borderStrong, width: current ? 3 : 2)));
  }
}

void showTimeline(BuildContext context, ReportItem r) {
  showModalBottomSheet(
    context: context,
    backgroundColor: context.c.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: ctx.c.borderStrong, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Status laporan', style: ctx.tt.titleLarge),
            Text('${r.facility} · ${r.place}',
                style: ctx.tt.bodyMedium?.copyWith(color: ctx.c.text2)),
            const SizedBox(height: 16),
            StatusTimeline(status: r.status),
          ]),
        ),
      ),
    ),
  );
}

