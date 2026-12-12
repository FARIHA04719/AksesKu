import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../services/location_service.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/real_map.dart';
import '../../widgets/widgets.dart';

/// Usul tempat baru. Tempat tampil sebagai "Menunggu" sampai admin menyetujui.
class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});
  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _desc = TextEditingController();
  String _category = kCategories.first;
  final Set<Need> _needs = {};
  final Set<String> _types = {};
  PickedPhoto? _photo;
  bool _loading = false, _submitted = false, _locating = false;
  // Lokasi tempat yang dipilih di peta mini (dikirim sebagai lat/lng).
  LatLng? _loc;
  final _pickerKey = GlobalKey<LocationPickerState>();

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _desc.dispose();
    super.dispose();
  }

  String? get _nameErr =>
      _submitted && _name.text.trim().length < 3 ? 'Nama tempat minimal 3 karakter.' : null;
  String? get _addrErr =>
      _submitted && _address.text.trim().length < 5 ? 'Tulis alamat dengan jelas, minimal 5 karakter.' : null;
  bool get _typesErr => _submitted && _types.isEmpty;

  // Peta pemilih hanya ada saat terhubung ke server (mode demo/offline tidak menyimpan koordinat).
  bool get _needLoc => app.repo.isRemote;
  bool get _locErr => _submitted && _needLoc && _loc == null;

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    final r = await LocationService.current();
    if (!mounted) return;
    setState(() => _locating = false);
    final p = r.point;
    if (p != null) {
      setState(() => _loc = p);
      _pickerKey.currentState?.focus(p);
    } else {
      _pickerKey.currentState?.focus(LocationService.fallback, zoom: 13);
      toast(context, '${r.problem ?? 'Lokasi belum bisa dibaca.'} Anda juga bisa mengetuk peta untuk memilih lokasi.',
          error: true);
    }
  }

  Future<void> _send() async {
    setState(() => _submitted = true);
    if (_nameErr != null || _addrErr != null || _types.isEmpty || _locErr) return;
    setState(() => _loading = true);
    try {
      await app.addPlace(
        placeName: _name.text.trim(),
        category: _category,
        address: _address.text.trim(),
        needs: {..._needs},
        facilityNotes: {for (final t in _types) t: _desc.text},
        photo: _photo,
        lat: _loc?.latitude,
        lng: _loc?.longitude,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(context, e.message, error: true);
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(context, 'Gagal mengirim. Periksa koneksi lalu coba lagi.', error: true);
      return;
    }
    if (!mounted) return;
    toast(context, 'Tempat terkirim dan menunggu verifikasi admin.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    return Scaffold(
      appBar: akAppBar(context, 'Tambah tempat'),
      body: Column(children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                AkField(
                    label: 'Nama tempat',
                    controller: _name,
                    hint: 'Contoh: Taman Flora',
                    error: _nameErr,
                    onChanged: (_) => setState(() {})),
                const SizedBox(height: 16),
                Text('Kategori', style: tt.labelMedium),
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
                      value: _category,
                      dropdownColor: c.surface,
                      style: tt.bodyLarge,
                      icon: Icon(Icons.keyboard_arrow_down, color: c.text),
                      items: [
                        for (final k in kCategories)
                          DropdownMenuItem(
                              value: k,
                              child: Row(children: [
                                Icon(categoryIcon(k), size: 20, color: c.primary),
                                const SizedBox(width: 12),
                                Flexible(child: Text(k)),
                              ])),
                      ],
                      onChanged: (v) => setState(() => _category = v ?? _category),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AkField(
                    label: 'Alamat',
                    controller: _address,
                    hint: 'Jalan dan kecamatan',
                    maxLines: 2,
                    error: _addrErr,
                    onChanged: (_) => setState(() {})),
                const SizedBox(height: 16),
                if (_needLoc) ...[
                  Text('Lokasi di peta', style: tt.labelMedium),
                  const SizedBox(height: 4),
                  Text('Ketuk peta untuk menaruh pin tepat di tempatnya, atau pakai lokasi Anda saat ini.',
                      style: tt.bodyMedium?.copyWith(color: c.text2)),
                  const SizedBox(height: 8),
                  Semantics(
                    container: true,
                    label:
                        'Peta pemilih lokasi. Ketuk peta untuk menaruh pin. Alternatif: gunakan tombol Pakai lokasi saya di bawah peta.',
                    child: LocationPicker(
                      key: _pickerKey,
                      value: _loc,
                      start: app.userLat != null && app.userLng != null
                          ? LatLng(app.userLat!, app.userLng!)
                          : null,
                      onChanged: (p) => setState(() => _loc = p),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                      _loc == null
                          ? 'Lokasi belum dipilih.'
                          : 'Lokasi dipilih: ${_loc!.latitude.toStringAsFixed(5)}, ${_loc!.longitude.toStringAsFixed(5)}',
                      style: tt.bodyMedium?.copyWith(color: _locErr ? c.err : c.text2)),
                  if (_locErr)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [
                        Icon(Icons.error_outline, size: 16, color: c.err),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text('Pilih lokasi tempat di peta.',
                                style: tt.bodyMedium?.copyWith(color: c.err))),
                      ]),
                    ),
                  const SizedBox(height: 4),
                  AkButton(_locating ? 'Mencari lokasi...' : 'Pakai lokasi saya saat ini',
                      kind: BtnKind.outline,
                      icon: Icons.my_location,
                      onPressed: _useMyLocation),
                  const SizedBox(height: 16),
                ],
                Text.rich(TextSpan(text: 'Cocok untuk', style: tt.labelMedium, children: [
                  TextSpan(text: ' (opsional)', style: tt.bodyMedium?.copyWith(color: c.text2)),
                ])),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final n in Need.values)
                    NeedChip(
                      label: n.label,
                      icon: n.icon,
                      selected: _needs.contains(n),
                      onTap: () => setState(
                          () => _needs.contains(n) ? _needs.remove(n) : _needs.add(n)),
                    ),
                ]),
                const SizedBox(height: 16),
                Text('Fasilitas yang ada', style: tt.labelMedium),
                const SizedBox(height: 4),
                Text('Pilih minimal satu.', style: tt.bodyMedium?.copyWith(color: c.text2)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final t in kFacilityTypes)
                    NeedChip(
                      label: t.name,
                      icon: t.icon,
                      selected: _types.contains(t.name),
                      onTap: () => setState(() =>
                          _types.contains(t.name) ? _types.remove(t.name) : _types.add(t.name)),
                    ),
                ]),
                if (_typesErr)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(children: [
                      Icon(Icons.error_outline, size: 16, color: c.err),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text('Pilih minimal satu fasilitas.',
                              style: tt.bodyMedium?.copyWith(color: c.err))),
                    ]),
                  ),
                const SizedBox(height: 16),
                AkField(
                    label: 'Keterangan',
                    optional: true,
                    controller: _desc,
                    maxLines: 4,
                    maxLength: 1000,
                    hint: 'Contoh: ramp di pintu utara, lift di dekat lobi'),
                const SizedBox(height: 8),
                Text.rich(TextSpan(text: 'Foto', style: tt.labelMedium, children: [
                  TextSpan(text: ' (opsional)', style: tt.bodyMedium?.copyWith(color: c.text2)),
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
                const InfoBanner('Tempat barumu dicek admin dulu sebelum berstatus Terverifikasi.'),
              ]),
            ),
          ),
        ),
        BottomBar(
            child: AkButton('Kirim untuk diverifikasi', loading: _loading, onPressed: _send)),
      ]),
    );
  }
}
