import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../services/location_service.dart';
import 'map_widgets.dart';

// ======================= PETA ASLI (OpenStreetMap + flutter_map) =======================
// Diimpor langsung oleh layar yang memakainya (tidak lewat widgets.dart).

const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _interaction = InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate);

TileLayer _osmTiles({void Function()? onError}) => TileLayer(
      urlTemplate: _tileUrl,
      userAgentPackageName: AppConfig.packageId,
      errorTileCallback: onError == null ? null : (tile, error, stack) => onError(),
    );

/// Atribusi wajib OpenStreetMap. Selalu tampil di setiap peta yang memakai tile OSM.
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      label: 'Peta oleh OpenStreetMap contributors',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: c.surface.withAlpha(235),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.border),
        ),
        child: Text('© OpenStreetMap contributors',
            style: TextStyle(fontSize: 12, height: 1.3, color: c.text)),
      ),
    );
  }
}

/// Titik biru lokasi pengguna.
class UserDot extends StatelessWidget {
  const UserDot({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: c.focus.withAlpha(50), shape: BoxShape.circle),
      child: Center(
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
              color: c.focus,
              shape: BoxShape.circle,
              border: Border.all(color: c.surface, width: 2)),
        ),
      ),
    );
  }
}

Widget _zoomBtn(Pal c, IconData icon, String tip, VoidCallback onTap) => Material(
      color: c.surface,
      elevation: 3,
      shape: CircleBorder(side: BorderSide(color: c.border)),
      child: IconButton(
        tooltip: tip,
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        icon: Icon(icon, color: c.primary),
        onPressed: onTap,
      ),
    );

// ---------------------------------------------------------------------------
// Peta Beranda
// ---------------------------------------------------------------------------

class RealMapView extends StatefulWidget {
  /// Tempat hasil filter/pencarian: hanya ini yang jadi pin.
  final List<Place> places;
  final Place? selected;
  final IconData pinIcon;
  final LatLng? me;
  final ValueChanged<Place> onSelect;

  /// Dipanggil sekali bila banyak tile gagal dimuat (mis. tanpa internet).
  final VoidCallback onTilesFailed;

  const RealMapView({
    super.key,
    required this.places,
    required this.selected,
    required this.pinIcon,
    required this.me,
    required this.onSelect,
    required this.onTilesFailed,
  });

  @override
  State<RealMapView> createState() => RealMapViewState();
}

class RealMapViewState extends State<RealMapView> {
  final MapController _mc = MapController();
  bool _ready = false, _reported = false;
  int _tileErrors = 0;
  String _key = '';
  Size _size = const Size(400, 600);

  static String _keyOf(List<Place> l) => l.map((p) => p.id).join(',');

  List<LatLng> get _pts => [
        for (final p in widget.places)
          if (p.lat != null && p.lng != null) LatLng(p.lat!, p.lng!)
      ];

  // Sisakan ruang untuk kolom pencarian + chip di atas dan tombol di bawah.
  EdgeInsets get _pad => EdgeInsets.fromLTRB(
      40, math.min(170, _size.height * 0.30), 40, math.min(110, _size.height * 0.22));

  @override
  void initState() {
    super.initState();
    _key = _keyOf(widget.places);
  }

  @override
  void didUpdateWidget(RealMapView old) {
    super.didUpdateWidget(old);
    final k = _keyOf(widget.places);
    if (k != _key) {
      _key = k;
      // Filter/pencarian berubah: kamera menyesuaikan ke hasil.
      WidgetsBinding.instance.addPostFrameCallback((_) => fitPlaces());
    }
  }

  @override
  void dispose() {
    _mc.dispose();
    super.dispose();
  }

  void fitPlaces() {
    if (!mounted || !_ready) return;
    final pts = _pts;
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _mc.move(pts.first, 16);
      return;
    }
    _mc.fitCamera(CameraFit.coordinates(coordinates: pts, padding: _pad, maxZoom: 17));
  }

  void zoomBy(double delta) {
    if (!_ready) return;
    final cam = _mc.camera;
    _mc.move(cam.center, (cam.zoom + delta).clamp(3.0, 18.0).toDouble());
  }

  void focus(LatLng p, {double zoom = 15}) {
    if (_ready) _mc.move(p, zoom);
  }

  void _onTileError() {
    _tileErrors++;
    if (_tileErrors >= 10 && !_reported) {
      _reported = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onTilesFailed();
      });
    }
  }

  String _label(Place p) {
    final fac = p.facilities.map((f) => f.type).toSet();
    return '${p.name}, ${p.verified ? 'terverifikasi' : 'menunggu verifikasi'}, '
        'fasilitas: ${fac.isEmpty ? 'belum tercatat' : fac.join(', ')}. Ketuk dua kali untuk memilih.';
  }

  @override
  Widget build(BuildContext context) {
    final pts = _pts;
    // Pin terpilih digambar paling akhir (di atas yang lain).
    final ordered = [...widget.places.where((p) => p.lat != null && p.lng != null)]
      ..sort((a, b) =>
          (identical(a, widget.selected) ? 1 : 0).compareTo(identical(b, widget.selected) ? 1 : 0));
    return LayoutBuilder(builder: (ctx, box) {
      _size = box.biggest;
      return Stack(children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _mc,
            options: MapOptions(
              initialCenter: widget.me ?? (pts.isEmpty ? LocationService.fallback : pts.first),
              initialZoom: 13,
              minZoom: 3,
              maxZoom: 18,
              initialCameraFit: pts.isEmpty
                  ? null
                  : CameraFit.coordinates(coordinates: pts, padding: _pad, maxZoom: 16),
              interactionOptions: _interaction,
              onMapReady: () => _ready = true,
            ),
            children: [
              _osmTiles(onError: _onTileError),
              MarkerLayer(markers: [
                if (widget.me != null)
                  Marker(
                      point: widget.me!,
                      width: 40,
                      height: 40,
                      child: const ExcludeSemantics(child: UserDot())),
                for (final p in ordered)
                  Marker(
                    point: LatLng(p.lat!, p.lng!),
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter, // ujung bawah pin tepat di koordinat
                    child: Semantics(
                      button: true,
                      label: _label(p),
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onSelect(p),
                        child: Center(
                            child: MapPin(
                                icon: widget.pinIcon, selected: identical(p, widget.selected))),
                      ),
                    ),
                  ),
              ]),
            ],
          ),
        ),
        const Positioned(left: 8, bottom: 4, child: OsmAttribution()),
      ]);
    });
  }
}

// ---------------------------------------------------------------------------
// Pemilih lokasi (peta mini) untuk layar Tambah Tempat
// ---------------------------------------------------------------------------

class LocationPicker extends StatefulWidget {
  final LatLng? value;
  final LatLng? start;
  final ValueChanged<LatLng> onChanged;
  const LocationPicker({super.key, required this.value, required this.onChanged, this.start});

  @override
  State<LocationPicker> createState() => LocationPickerState();
}

class LocationPickerState extends State<LocationPicker> {
  final MapController _mc = MapController();
  bool _ready = false;

  @override
  void dispose() {
    _mc.dispose();
    super.dispose();
  }

  void focus(LatLng p, {double zoom = 16}) {
    if (_ready) _mc.move(p, zoom);
  }

  void _zoom(double d) {
    if (!_ready) return;
    final cam = _mc.camera;
    _mc.move(cam.center, (cam.zoom + d).clamp(3.0, 18.0).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final v = widget.value;
    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.borderStrong, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _mc,
            options: MapOptions(
              initialCenter: v ?? widget.start ?? LocationService.fallback,
              initialZoom: v != null ? 16 : 13,
              minZoom: 3,
              maxZoom: 18,
              interactionOptions: _interaction,
              onMapReady: () => _ready = true,
              onTap: (_, point) => widget.onChanged(point),
            ),
            children: [
              _osmTiles(),
              MarkerLayer(markers: [
                if (v != null)
                  Marker(
                    point: v,
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: const ExcludeSemantics(
                        child: Center(child: MapPin(icon: Icons.place, selected: true))),
                  ),
              ]),
            ],
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Column(children: [
            _zoomBtn(c, Icons.add, 'Perbesar peta', () => _zoom(1)),
            const SizedBox(height: 6),
            _zoomBtn(c, Icons.remove, 'Perkecil peta', () => _zoom(-1)),
          ]),
        ),
        const Positioned(left: 8, bottom: 4, child: OsmAttribution()),
      ]),
    );
  }
}
