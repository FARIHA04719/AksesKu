import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= DETAIL TEMPAT =======================

class PlaceDetailScreen extends StatelessWidget {
  final Place place;
  const PlaceDetailScreen({super.key, required this.place});

  Future<void> _review(BuildContext context) async {
    if (!await ensureLogin(context)) return;
    if (!context.mounted) return;
    final ctl = TextEditingController();
    int rating = 0;
    bool err = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.c.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 16, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                      child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                              color: ctx.c.borderStrong,
                              borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 16),
                  Text('Tulis ulasan', style: ctx.tt.titleLarge),
                  Text(place.name,
                      style: ctx.tt.bodyMedium?.copyWith(color: ctx.c.text2)),
                  const SizedBox(height: 12),
                  StarRating(
                      value: rating.toDouble(),
                      onChanged: (v) => setS(() {
                            rating = v;
                            err = false;
                          })),
                  Text(rating == 0 ? 'Belum dipilih' : '$rating dari 5 dipilih',
                      style: ctx.tt.bodyMedium?.copyWith(color: ctx.c.text2)),
                  if (err)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(children: [
                        Icon(Icons.error_outline, size: 16, color: ctx.c.err),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text('Pilih rating dulu sebelum mengirim ulasan.',
                                style: ctx.tt.bodyMedium?.copyWith(color: ctx.c.err))),
                      ]),
                    ),
                  const SizedBox(height: 16),
                  AkField(
                      label: 'Ulasan',
                      optional: true,
                      controller: ctl,
                      maxLines: 4,
                      maxLength: 1000,
                      hint: 'Ceritakan pengalamanmu'),
                  const SizedBox(height: 16),
                  AkButton('Kirim ulasan', onPressed: () async {
                    if (rating == 0) {
                      setS(() => err = true);
                      return;
                    }
                    try {
                      await app.submitReview(
                          place,
                          Review(app.name, rating,
                              ctl.text.trim().isEmpty ? 'Tanpa komentar.' : ctl.text.trim(),
                              fmtDate(DateTime.now())));
                    } on ApiException catch (e) {
                      if (ctx.mounted) toast(ctx, e.message, error: true);
                      return;
                    }
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!context.mounted) return;
                    toast(context, 'Ulasan terkirim. Terima kasih.');
                  }),
                ]),
          ),
        ),
      ),
    );
  }

  Widget _facility(BuildContext context, Facility f) {
    final c = context.c;
    final tt = context.tt;
    final (kind, label) = switch (f.cond) {
      Cond.baik => (BadgeKind.ok, 'Baik'),
      Cond.rusak => (BadgeKind.warn, 'Rusak'),
      Cond.tidakAda => (BadgeKind.err, 'Tidak ada'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.border))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconTile(iconFor(f.type)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(f.type, style: tt.labelLarge),
            const SizedBox(height: 2),
            Text(f.note, style: tt.bodyMedium?.copyWith(color: c.text2)),
            const SizedBox(height: 8),
            StatusBadge(kind, label),
          ]),
        ),
        IconButton(
          tooltip: 'Laporkan masalah: ${f.type}',
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: Icon(Icons.flag_outlined, color: c.text2),
          onPressed: () async {
            if (!await ensureLogin(context)) return;
            if (!context.mounted) return;
            Navigator.of(context).pushNamed(AppRoutes.report,
                arguments: ReportArgs(place, f));
          },
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) => Scaffold(
        body: Column(children: [
          Expanded(
            child: ListView(padding: EdgeInsets.zero, children: [
              SizedBox(
                height: 220,
                child: Stack(children: [
                  Positioned.fill(
                      child: ExcludeSemantics(
                          child: place.photoUrl == null
                              ? CustomPaint(painter: SkylinePainter(c))
                              : Image.network(place.photoUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      CustomPaint(painter: SkylinePainter(c))))),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        IconButton(
                          tooltip: 'Kembali',
                          style: IconButton.styleFrom(
                              backgroundColor: c.surface, minimumSize: const Size(48, 48)),
                          icon: Icon(Icons.arrow_back, color: c.text),
                          onPressed: () => Navigator.pop(context),
                        ),
                        FavButton(place.id, onSurface: true),
                      ]),
                    ),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                          color: c.surface, borderRadius: BorderRadius.circular(999)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.photo_camera_outlined, size: 18, color: c.text),
                        const SizedBox(width: 6),
                        Text('4 foto', style: tt.labelMedium),
                      ]),
                    ),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(place.name, style: tt.headlineMedium),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.place_outlined, size: 20, color: c.text2),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text('${place.category} · ${place.address}, Surabaya',
                            style: tt.bodyLarge?.copyWith(color: c.text2))),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.star, size: 20, color: c.star),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text.rich(TextSpan(children: [
                        TextSpan(
                            text: place.ratingText,
                            style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                        TextSpan(
                            text: ' dari 5 · ${place.reviewCount} ulasan',
                            style: tt.bodyLarge?.copyWith(color: c.text2)),
                      ])),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    StatusBadge(place.verified ? BadgeKind.verified : BadgeKind.pending,
                        place.verified ? 'Terverifikasi' : 'Menunggu'),
                    Text(place.verified ? 'Dicek ${place.checked}' : 'Belum dicek admin',
                        style: tt.bodySmall?.copyWith(color: c.text2)),
                  ]),
                  if (place.needs.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Cocok untuk', style: tt.labelMedium),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final n in place.needs)
                        Container(
                          constraints: const BoxConstraints(minHeight: 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: c.primaryTint,
                              borderRadius: BorderRadius.circular(999)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            ExcludeSemantics(child: Icon(n.icon, size: 18, color: c.primaryPressed)),
                            const SizedBox(width: 6),
                            Text(n.label,
                                style: tt.labelMedium?.copyWith(color: c.primaryPressed)),
                          ]),
                        ),
                    ]),
                  ],
                  const SizedBox(height: 24),
                  Text('Fasilitas ramah akses', style: tt.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                      '${place.facilities.length} fasilitas ${place.verified ? 'terverifikasi' : 'menunggu verifikasi'}',
                      style: tt.bodyMedium?.copyWith(color: c.text2)),
                  const SizedBox(height: 4),
                  for (final f in place.facilities) _facility(context, f),
                  const SizedBox(height: 24),
                  Text('Ulasan', style: tt.titleLarge),
                  const SizedBox(height: 12),
                  if (place.reviews.isEmpty)
                    Text('Belum ada ulasan. Jadilah yang pertama menulis.',
                        style: tt.bodyLarge?.copyWith(color: c.text2))
                  else
                    for (final r in place.reviews)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AkCard(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(r.name, style: tt.labelLarge)),
                              Text(r.date, style: tt.bodySmall?.copyWith(color: c.text2)),
                            ]),
                            const SizedBox(height: 4),
                            StarRating(value: r.rating.toDouble()),
                            const SizedBox(height: 8),
                            Text(r.text, style: tt.bodyLarge),
                          ]),
                        ),
                      ),
                ]),
              ),
            ]),
          ),
          Container(
            decoration: BoxDecoration(
                color: c.surface, border: Border(top: BorderSide(color: c.border))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(
                      child: AkButton('Tulis ulasan',
                          kind: BtnKind.outline, onPressed: () => _review(context))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: AkButton('Tambah fasilitas', icon: Icons.add, onPressed: () async {
                    if (!await ensureLogin(context)) return;
                    if (!context.mounted) return;
                    Navigator.of(context)
                        .pushNamed(AppRoutes.addFacility, arguments: place);
                  })),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

