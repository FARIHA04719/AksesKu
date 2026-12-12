import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= TAMBAH FASILITAS =======================

class AddFacilityScreen extends StatefulWidget {
  final Place place;
  const AddFacilityScreen({super.key, required this.place});
  @override
  State<AddFacilityScreen> createState() => _AddFacilityScreenState();
}

class _AddFacilityScreenState extends State<AddFacilityScreen> {
  String _type = kFacilityTypes.first.name;
  int _cond = 0;
  final _desc = TextEditingController();
  PickedPhoto? _photo;
  bool _loading = false;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _loading = true);
    try {
      await app.submitFacility(
        PendingItem(
          id: app.newId(),
          placeId: widget.place.id,
          type: _type,
          place: widget.place.name,
          by: app.name,
          date: fmtDate(DateTime.now()),
          desc: _desc.text.trim().isEmpty ? 'Tanpa keterangan.' : _desc.text.trim(),
          cond: _cond == 0 ? Cond.baik : Cond.rusak,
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
    toast(context, 'Data terkirim dan menunggu verifikasi admin.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    return Scaffold(
      appBar: akAppBar(context, 'Tambah fasilitas'),
      body: Column(children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Text('Tempat', style: tt.labelMedium),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border, width: 1.5)),
                  child: Row(children: [
                    Icon(Icons.place_outlined, color: c.text2),
                    const SizedBox(width: 12),
                    Expanded(child: Text(widget.place.name, style: tt.bodyLarge)),
                    Icon(Icons.lock_outline, color: c.text2),
                  ]),
                ),
                const SizedBox(height: 16),
                Text('Jenis fasilitas', style: tt.labelMedium),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.borderStrong, width: 1.5)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _type,
                      dropdownColor: c.surface,
                      style: tt.bodyLarge,
                      icon: Icon(Icons.keyboard_arrow_down, color: c.text),
                      items: [
                        for (final t in kFacilityTypes)
                          DropdownMenuItem(
                              value: t.name,
                              child: Row(children: [
                                Icon(t.icon, size: 20, color: c.primary),
                                const SizedBox(width: 12),
                                Flexible(child: Text(t.name)),
                              ])),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? _type),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Kondisi saat ini', style: tt.labelMedium),
                const SizedBox(height: 8),
                Segmented(
                    options: const ['Baik', 'Rusak'],
                    index: _cond,
                    onChanged: (i) => setState(() => _cond = i)),
                const SizedBox(height: 16),
                AkField(
                    label: 'Keterangan',
                    optional: true,
                    controller: _desc,
                    maxLines: 4,
                    maxLength: 1000,
                    hint: 'Contoh: ramp di pintu utara, lebar sekitar 120 cm'),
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
                      child: Text('Maks. 4 MB per foto.',
                          style: tt.bodyMedium?.copyWith(color: c.text2))),
                ]),
                const SizedBox(height: 16),
                const InfoBanner('Data barumu dicek admin dulu sebelum tampil di peta.'),
              ]),
            ),
          ),
        ),
        BottomBar(child: AkButton('Kirim untuk diverifikasi', loading: _loading, onPressed: _send)),
      ]),
    );
  }
}

