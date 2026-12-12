import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/mock_data.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../widgets/real_map.dart';
import '../../widgets/widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Peta ilustrasi (cadangan): geser/zoom lewat InteractiveViewer.
  final TransformationController _tc = TransformationController();
  Size _box = const Size(400, 600);
  // Peta asli (OpenStreetMap).
  final _mapKey = GlobalKey<RealMapViewState>();
  LatLng? _me;
  bool _locating = false, _tileFailed = false;
  Need? _need;
  final Set<String> _types = {};
  Place? _sel;
  bool _list = false, _byRating = false;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    _tc.dispose();
    super.dispose();
  }

  /// Zoom di sekitar titik tengah peta.
  void _zoom(double factor, Size box) {
    final cur = _tc.value.getMaxScaleOnAxis();
    final next = (cur * factor).clamp(1.0, 3.5).toDouble();
    if (next <= 1.0) {
      _tc.value = Matrix4.identity();
      return;
    }
    final k = next / cur;
    final cx = box.width / 2, cy = box.height / 2;
    _tc.value = Matrix4.translationValues(cx, cy, 0) *
        Matrix4.diagonal3Values(k, k, 1) *
        Matrix4.translationValues(-cx, -cy, 0) *
        _tc.value;
  }

  /// Peta asli dipakai bila ada tempat berkoordinat dan tile bisa dimuat; selain itu peta ilustrasi.
  bool get _useReal => !_tileFailed && kPlaces.any((p) => p.lat != null && p.lng != null);

  void _zoomIn() {
    if (_useReal) {
      _mapKey.currentState?.zoomBy(1);
    } else {
      _zoom(1.5, _box);
    }
  }

  void _zoomOut() {
    if (_useReal) {
      _mapKey.currentState?.zoomBy(-1);
    } else {
      _zoom(1 / 1.5, _box);
    }
  }

  /// Tombol "Lokasi saya": izin + posisi lewat geolocator. Gagal/ditolak tidak crash: kamera ke pusat
  /// Surabaya dan pesan ramah dengan langkah berikutnya.
  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);
    final r = await LocationService.current();
    if (!mounted) return;
    setState(() => _locating = false);
    final p = r.point;
    if (p != null) {
      setState(() => _me = p);
      // Jarak (km) dihitung server dari titik ini; lat/lng hanya dikirim karena lokasi diketahui.
      await app.updateUserLocation(p.latitude, p.longitude);
      if (!mounted) return;
      _mapKey.currentState?.focus(p, zoom: 15);
      if (!_useReal) _tc.value = Matrix4.identity();
      toast(context, 'Lokasi Anda ditemukan. Jarak tempat diperbarui.');
    } else {
      _mapKey.currentState?.focus(LocationService.fallback, zoom: 13);
      if (!_useReal) _tc.value = Matrix4.identity();
      toast(context, r.problem ?? 'Lokasi belum bisa dibaca. Coba lagi sebentar lagi.', error: true);
    }
  }

  Widget _mapBtn(Pal c, IconData icon, String tip, VoidCallback onTap) => Material(
        color: c.surface,
        elevation: 4,
        shape: CircleBorder(side: BorderSide(color: c.border)),
        child: IconButton(
          tooltip: tip,
          style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
          icon: Icon(icon, color: c.primary),
          onPressed: onTap,
        ),
      );

  List<Place> get _places {
    final q = _q.text.trim().toLowerCase();
    final l = kPlaces.where((p) {
      final okNeed = _need == null || p.needs.contains(_need);
      final okQ = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.address.toLowerCase().contains(q);
      final okTypes = _types.every((t) => p.facilities.any((f) => f.type == t));
      return okNeed && okQ && okTypes;
    }).toList();
    if (_byRating) {
      l.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      l.sort((a, b) => a.km.compareTo(b.km));
    }
    return l;
  }

  void _open(Place p) =>
      Navigator.of(context).pushNamed(AppRoutes.place, arguments: p);

  void _setNeed(Need? n) => setState(() {
        _need = n;
        _sel = null;
      });

  void _reset() => setState(() {
        _need = null;
        _types.clear();
        _sel = null;
        _q.clear();
      });

  /// Sheet "Filter Kebutuhan Akses": kebutuhan pengguna + jenis fasilitas.
  void _openFilter() {
    Need? need = _need;
    final types = {..._types};
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.c.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final c = ctx.c;
          final tt = ctx.tt;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                        child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                                color: c.borderStrong,
                                borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 16),
                    Text('Filter Kebutuhan Akses', style: tt.titleLarge),
                    const SizedBox(height: 16),
                    Text('Kebutuhan akses', style: tt.labelMedium),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      NeedChip(label: 'Semua', selected: need == null, onTap: () => setS(() => need = null)),
                      for (final n in Need.values)
                        NeedChip(
                            label: n.label,
                            icon: n.icon,
                            selected: need == n,
                            onTap: () => setS(() => need = n)),
                    ]),
                    const SizedBox(height: 20),
                    Text('Jenis fasilitas', style: tt.labelMedium),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final t in kFacilityTypes)
                        NeedChip(
                            label: t.name,
                            icon: t.icon,
                            selected: types.contains(t.name),
                            onTap: () => setS(() =>
                                types.contains(t.name) ? types.remove(t.name) : types.add(t.name))),
                    ]),
                    const SizedBox(height: 24),
                    Row(children: [
                      Expanded(
                          child: AkButton('Reset', kind: BtnKind.outline, onPressed: () {
                        setS(() {
                          need = null;
                          types.clear();
                        });
                      })),
                      const SizedBox(width: 12),
                      Expanded(
                          child: AkButton('Terapkan', onPressed: () {
                        setState(() {
                          _need = need;
                          _types
                            ..clear()
                            ..addAll(types);
                          _sel = null;
                        });
                        Navigator.pop(ctx);
                      })),
                    ]),
                  ]),
            ),
          );
        },
      ),
    );
  }

  Widget _chips() => ChipRow([
        NeedChip(label: 'Semua', selected: _need == null, onTap: () => _setNeed(null)),
        for (final n in Need.values)
          NeedChip(label: n.label, icon: n.icon, selected: _need == n, onTap: () => _setNeed(n)),
      ]);

  Widget _search(BuildContext context) {
    final c = context.c;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: const [
          BoxShadow(color: Color(0x24173626), blurRadius: 16, offset: Offset(0, 4))
        ],
      ),
      child: Row(children: [
        const SizedBox(width: 16),
        Icon(Icons.search, color: c.text2),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _q,
            onChanged: (_) => setState(() => _sel = null),
            style: context.tt.bodyLarge,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Cari tempat atau alamat',
              hintStyle: context.tt.bodyLarge?.copyWith(color: c.text2),
            ),
          ),
        ),
        if (_q.text.isNotEmpty)
          IconButton(
              tooltip: 'Hapus pencarian',
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                    _q.clear();
                    _sel = null;
                  })),
        Badge(
          isLabelVisible: _types.isNotEmpty,
          label: Text('${_types.length}'),
          child: IconButton(
            tooltip: 'Filter kebutuhan akses',
            icon: Icon(Icons.tune_rounded, color: c.primary),
            onPressed: _openFilter,
          ),
        ),
        const SizedBox(width: 4),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) => _list ? _listView(ctx) : _mapView(ctx),
    );
  }

  /// Peta ilustrasi (cadangan): dipakai bila tempat belum berkoordinat (mode demo/offline)
  /// atau tile peta online gagal dimuat.
  Widget _illustratedMap(Pal c, List<Place> ordered) {
    return LayoutBuilder(builder: (ctx, box) {
      _box = box.biggest;
      final w = box.maxWidth, h = box.maxHeight;
      // Peta bisa digeser (drag) dan dizoom (cubit / tombol + dan -).
      return InteractiveViewer(
        transformationController: _tc,
        minScale: 1,
        maxScale: 3.5,
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: MapPainter(c))),
            Positioned(
              left: w * 0.30 - 20,
              top: h * 0.60 - 20,
              child: const ExcludeSemantics(child: UserDot()),
            ),
            for (final p in ordered)
              Positioned(
                left: p.dx * w - 24,
                top: (0.30 + p.dy * 0.62) * h - 48,
                child: Semantics(
                  button: true,
                  label:
                      '${p.name}, ${p.verified ? 'terverifikasi' : 'menunggu verifikasi'}, ${p.facilities.length} fasilitas. Ketuk dua kali untuk memilih.',
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _sel = p),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: MapPin(
                            icon: _need?.icon ?? Icons.accessible, selected: identical(p, _sel)),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    });
  }

  // ---------- Tampilan peta ----------
  Widget _mapView(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final places = _places;
    final ordered = [...places]..sort((a, b) =>
        (identical(a, _sel) ? 1 : 0).compareTo(identical(b, _sel) ? 1 : 0));
    return Scaffold(
      body: Column(children: [
        Expanded(
          child: Stack(children: [
            // Lapisan peta: asli (OSM) atau ilustrasi (cadangan).
            Positioned.fill(
              child: _useReal
                  ? RealMapView(
                      key: _mapKey,
                      places: places,
                      selected: _sel,
                      pinIcon: _need?.icon ?? Icons.accessible,
                      me: _me,
                      onSelect: (p) => setState(() => _sel = p),
                      onTilesFailed: () {
                        if (mounted) setState(() => _tileFailed = true);
                      },
                    )
                  : _illustratedMap(c, ordered),
            ),
            Positioned(
              left: 16,
              bottom: 32,
              child: Semantics(
                button: true,
                label: 'Tambah tempat baru',
                excludeSemantics: true,
                child: Material(
                  color: c.accent,
                  elevation: 4,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () async {
                      if (!await ensureLogin(context)) return;
                      if (!context.mounted) return;
                      Navigator.of(context).pushNamed(AppRoutes.addPlace);
                    },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.add_location_alt_outlined, color: c.onAccent),
                        const SizedBox(width: 8),
                        Text('Tambah tempat',
                            style: context.tt.labelLarge?.copyWith(color: c.onAccent)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 32,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _mapBtn(c, Icons.add, 'Perbesar peta', _zoomIn),
                const SizedBox(height: 8),
                _mapBtn(c, Icons.remove, 'Perkecil peta', _zoomOut),
                const SizedBox(height: 8),
                _mapBtn(c, _locating ? Icons.sync : Icons.my_location,
                    _locating ? 'Mencari lokasi Anda' : 'Lokasi saya', _locate),
              ]),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: _search(context)),
                  _chips(),
                ]),
              ),
            ),
          ]),
        ),
        // ----- bottom sheet ringkasan -----
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: const [
              BoxShadow(color: Color(0x24173626), blurRadius: 16, offset: Offset(0, -4))
            ],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: c.borderStrong, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Sekitar Anda · ${places.length} tempat ditemukan', style: tt.titleLarge),
                  Text('${_need?.label ?? 'Semua kebutuhan'}${_types.isEmpty ? '' : ' · ${_types.length} jenis fasilitas'}',
                      style: tt.bodyMedium?.copyWith(color: c.text2)),
                ]),
              ),
              AkButton('Tampilan daftar',
                  kind: BtnKind.text,
                  expand: false,
                  icon: Icons.list,
                  onPressed: () => setState(() => _list = true)),
            ]),
            const SizedBox(height: 12),
            if (_tileFailed && kPlaces.any((p) => p.lat != null && p.lng != null)) ...[
              const InfoBanner(
                  'Peta online belum bisa dimuat. Periksa koneksi internet; sementara ditampilkan peta ilustrasi.',
                  icon: Icons.cloud_off_outlined),
              AkButton('Coba peta online lagi',
                  kind: BtnKind.text,
                  icon: Icons.refresh,
                  onPressed: () => setState(() => _tileFailed = false)),
              const SizedBox(height: 4),
            ],
            if (_sel != null && places.contains(_sel))
              PlaceCard(
                  place: _sel!,
                  selected: true,
                  showFav: false,
                  showChecked: true,
                  onTap: () => _open(_sel!))
            else
              Text(places.isEmpty
                      ? 'Belum ada tempat yang cocok. Coba lepas satu filter.'
                      : 'Ketuk pin di peta untuk melihat ringkasan tempat.',
                  style: tt.bodyLarge?.copyWith(color: c.text2)),
          ]),
        ),
      ]),
    );
  }

  // ---------- Tampilan daftar ----------
  Widget _listView(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final places = _places;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text('Tempat di sekitar', style: tt.headlineMedium)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Segmented(
              options: const ['Peta', 'Daftar'],
              icons: const [Icons.map_outlined, Icons.view_list_outlined],
              index: 1,
              onChanged: (i) => setState(() => _list = i == 1),
            ),
          ),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _search(context)),
          const SizedBox(height: 8),
          _chips(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            child: Row(children: [
              Expanded(
                  child: Text(
                      '${places.length} tempat · urut ${_byRating ? 'rating' : 'terdekat'}',
                      style: tt.bodyMedium?.copyWith(color: c.text2))),
              AkButton('Urutkan',
                  kind: BtnKind.text,
                  expand: false,
                  icon: Icons.swap_vert,
                  onPressed: () => setState(() => _byRating = !_byRating)),
            ]),
          ),
          Expanded(
            child: places.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: 'Belum ada tempat yang cocok',
                    body: 'Coba perbesar radius atau lepas satu filter.',
                    action: 'Hapus filter',
                    onAction: _reset)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: places.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => PlaceCard(
                        place: places[i], onTap: () => _open(places[i])),
                  ),
          ),
        ]),
      ),
    );
  }
}

