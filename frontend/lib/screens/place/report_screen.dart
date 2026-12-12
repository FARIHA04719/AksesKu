import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= LAPOR MASALAH =======================

class ReportScreen extends StatefulWidget {
  final Place place;
  final Facility facility;
  const ReportScreen({super.key, required this.place, required this.facility});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _problems = ['Rusak atau tidak berfungsi', 'Sudah tidak ada', 'Lainnya'];
  int _p = 0;
  final _desc = TextEditingController();
  bool _touched = false, _loading = false;
  PickedPhoto? _photo;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  String? get _err {
    final n = _desc.text.trim().length;
    if (!_touched || n >= 10) return null;
    return 'Tulis minimal 10 karakter. Kurang ${10 - n} lagi.';
  }

  Future<void> _send() async {
    setState(() => _touched = true);
    if (_desc.text.trim().length < 10) return;
    setState(() => _loading = true);
    try {
      await app.submitReport(
        ReportItem(
          id: app.newId(),
          placeId: widget.place.id,
          facilityId: widget.facility.id,
          problem: const ['damaged', 'missing', 'other'][_p],
          facility: widget.facility.type,
          place: widget.place.name,
          desc: _desc.text.trim(),
          date: fmtDate(DateTime.now()),
          by: app.name,
          status: RStatus.dikirim,
        ),
        photo: _photo,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(context, e.message, error: true);
      return;
    }
    if (!mounted) return;
    toast(context, 'Laporan terkirim. Terima kasih.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final f = widget.facility;
    final (kind, label) = switch (f.cond) {
      Cond.baik => (BadgeKind.ok, 'Baik'),
      Cond.rusak => (BadgeKind.warn, 'Rusak'),
      Cond.tidakAda => (BadgeKind.err, 'Tidak ada'),
    };
    return Scaffold(
      appBar: akAppBar(context, 'Lapor masalah'),
      body: Column(children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                AkCard(
                  child: Row(children: [
                    IconTile(iconFor(f.type)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(f.type, style: tt.titleMedium),
                        Text(widget.place.name,
                            style: tt.bodyMedium?.copyWith(color: c.text2)),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(kind, label),
                  ]),
                ),
                const SizedBox(height: 24),
                Text('Apa masalahnya?', style: tt.labelMedium),
                const SizedBox(height: 8),
                for (var i = 0; i < _problems.length; i++) ...[
                  RadioRow(
                      label: _problems[i],
                      selected: _p == i,
                      onTap: () => setState(() => _p = i)),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 8),
                AkField(
                  label: 'Ceritakan singkat',
                  controller: _desc,
                  maxLines: 4,
                  maxLength: 1000,
                  hint: 'Contoh: pintu geser macet, tidak bisa dibuka dari dalam',
                  error: _err,
                  onChanged: (_) => setState(() => _touched = true),
                ),
                const SizedBox(height: 8),
                Text.rich(TextSpan(text: 'Foto', style: tt.labelMedium, children: [
                  TextSpan(
                      text: ' (opsional)',
                      style: tt.bodyMedium?.copyWith(color: c.text2)),
                ])),
                const SizedBox(height: 8),
                Row(children: [
                  PhotoSlot(
                      photo: _photo,
                      onAdd: () async {
                        final p = await pickPhoto(context);
                        if (p != null && mounted) setState(() => _photo = p);
                      },
                      onRemove: () => setState(() => _photo = null)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text('Foto membantu admin memeriksa lebih cepat.',
                          style: tt.bodyMedium?.copyWith(color: c.text2))),
                ]),
              ]),
            ),
          ),
        ),
        BottomBar(child: AkButton('Kirim laporan', loading: _loading, onPressed: _send)),
      ]),
    );
  }
}

