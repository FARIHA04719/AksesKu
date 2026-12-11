import 'dart:typed_data';

/// Foto yang dipilih pengguna (disimpan di memori; berjalan di Android, web, dan desktop).
class PickedPhoto {
  final String name;
  final Uint8List bytes;
  const PickedPhoto(this.name, this.bytes);
}
