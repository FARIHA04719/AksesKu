import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme.dart';
import '../data/picked_photo.dart';
import 'widgets.dart';

export '../data/picked_photo.dart';

// ======================= FOTO =======================

class _DashPainter extends CustomPainter {
  final Color color;
  _DashPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(12)));
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter o) => o.color != color;
}

/// Membuka galeri/pemilih berkas. Mengembalikan null jika dibatalkan atau gagal.
Future<PickedPhoto?> pickPhoto(BuildContext context, {int maxMb = 4}) async {
  try {
    final x = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (x == null) return null;
    final bytes = await x.readAsBytes();
    if (bytes.lengthInBytes > maxMb * 1024 * 1024) {
      if (context.mounted) {
        toast(context, 'Foto lebih dari $maxMb MB. Pilih foto yang lebih kecil.', error: true);
      }
      return null;
    }
    return PickedPhoto(x.name, bytes);
  } catch (_) {
    if (context.mounted) {
      toast(context, 'Foto tidak bisa dibuka. Coba pilih foto lain.', error: true);
    }
    return null;
  }
}

class PhotoSlot extends StatelessWidget {
  final PickedPhoto? photo;
  final VoidCallback onAdd, onRemove;
  const PhotoSlot(
      {super.key, this.photo, required this.onAdd, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (photo == null) {
      return Semantics(
        button: true,
        label: 'Tambah foto',
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onAdd,
          child: CustomPaint(
            painter: _DashPainter(c.borderStrong),
            child: SizedBox(
              width: 104,
              height: 96,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.photo_camera_outlined, color: c.text2),
                const SizedBox(height: 4),
                Text('Tambah foto', style: context.tt.labelMedium),
              ]),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 112,
      height: 104,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: 0,
          bottom: 0,
          child: Semantics(
            image: true,
            label: 'Foto dipilih: ${photo!.name}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 104,
                height: 96,
                decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.border)),
                child: Image.memory(photo!.bytes,
                    fit: BoxFit.cover, excludeFromSemantics: true),
              ),
            ),
          ),
        ),
        Positioned(
          top: -8,
          right: -4,
          child: IconButton(
            tooltip: 'Hapus foto',
            style: IconButton.styleFrom(
                backgroundColor: c.surface,
                side: BorderSide(color: c.borderStrong),
                minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
          ),
        ),
      ]),
    );
  }
}
