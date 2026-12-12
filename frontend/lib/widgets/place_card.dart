import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import 'widgets.dart';

// ======================= KARTU TEMPAT =======================

class PlaceThumb extends StatelessWidget {
  final Place place;
  const PlaceThumb(this.place, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: c.primaryTint,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: place.photoUrl == null
            ? Icon(place.catIcon, size: 32, color: c.primary)
            : Image.network(place.photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(place.catIcon, size: 32, color: c.primary)),
      ),
    );
  }
}

class FavButton extends StatelessWidget {
  final int id;
  final bool onSurface;
  const FavButton(this.id, {super.key, this.onSurface = false});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fav = app.favorites.contains(id);
    return IconButton(
      tooltip: fav ? 'Hapus dari favorit' : 'Tambah ke favorit',
      style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: onSurface ? c.surface : null),
      icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: c.primary),
      onPressed: () async {
        if (!await ensureLogin(context)) return;
        final ok = await app.toggleFav(id);
        if (!ok && context.mounted) {
          toast(context, 'Favorit belum tersimpan. Periksa koneksi lalu coba lagi.', error: true);
        }
      },
    );
  }
}

class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;
  final bool selected, showFav, showChecked;
  const PlaceCard(
      {super.key,
      required this.place,
      required this.onTap,
      this.selected = false,
      this.showFav = true,
      this.showChecked = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    return Stack(children: [
      Material(
        color: selected ? c.primaryTint : c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
                color: selected ? c.primary : c.border, width: selected ? 2 : 1)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PlaceThumb(place),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                      padding: EdgeInsets.only(right: showFav ? 36 : 0),
                      child: Text(place.name, style: tt.titleMedium)),
                  const SizedBox(height: 4),
                  Text('${place.address} · ${place.kmText}',
                      style: tt.bodyMedium?.copyWith(color: c.text2)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge(
                          place.verified ? BadgeKind.verified : BadgeKind.pending,
                          place.verified ? 'Terverifikasi' : 'Menunggu'),
                      if (place.broken > 0)
                        StatusBadge(BadgeKind.warn, '${place.broken} rusak')
                      else
                        const StatusBadge(BadgeKind.ok, 'Baik'),
                      if (showChecked && place.verified)
                        Text('Dicek ${place.checked}',
                            style: tt.bodySmall?.copyWith(color: c.text2)),
                    ],
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
      if (showFav) Positioned(top: 4, right: 4, child: FavButton(place.id)),
    ]);
  }
}

