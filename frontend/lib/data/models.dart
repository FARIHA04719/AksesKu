import 'package:flutter/material.dart';

// ======================= MODEL =======================

enum Need { wheelchair, blind, deaf, elderly }

extension NeedX on Need {
  String get label => switch (this) {
        Need.wheelchair => 'Kursi roda',
        Need.blind => 'Tunanetra',
        Need.deaf => 'Tunarungu',
        Need.elderly => 'Lansia',
      };
  IconData get icon => switch (this) {
        Need.wheelchair => Icons.accessible,
        Need.blind => Icons.visibility_off_outlined,
        Need.deaf => Icons.hearing,
        Need.elderly => Icons.elderly,
      };
}

enum Cond { baik, rusak, tidakAda }

class FacilityType {
  final String name;
  final IconData icon;
  const FacilityType(this.name, this.icon);
}

const kFacilityTypes = <FacilityType>[
  FacilityType('Ramp', Icons.trending_up),
  FacilityType('Lift', Icons.elevator_outlined),
  FacilityType('Toilet khusus difabel', Icons.wc),
  FacilityType('Parkir difabel', Icons.local_parking),
  FacilityType('Guiding block', Icons.blind),
  FacilityType('Pintu lebar', Icons.door_sliding_outlined),
  FacilityType('Penanda suara', Icons.volume_up_outlined),
  FacilityType('Informasi visual', Icons.subtitles_outlined),
];

IconData iconFor(String type) => kFacilityTypes
    .firstWhere((t) => t.name == type, orElse: () => kFacilityTypes.first)
    .icon;

class Facility {
  final int? id;
  final String type;
  String note;
  Cond cond;
  Facility(this.type, this.note, this.cond, {this.id});
}

class Review {
  final String name, text, date;
  final int rating;
  Review(this.name, this.rating, this.text, this.date);
}

class Place {
  final int id;
  final String name, category, address;
  final IconData catIcon;
  double km;
  final double dx, dy;
  final double? lat, lng;
  String? photoUrl;
  double rating;
  int reviewCount;
  bool verified;
  String checked;
  final Set<Need> needs;
  final List<Facility> facilities;
  final List<Review> reviews;

  Place({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.catIcon,
    required this.km,
    required this.dx,
    required this.dy,
    this.lat,
    this.lng,
    this.photoUrl,
    required this.rating,
    required this.reviewCount,
    required this.verified,
    required this.checked,
    required this.needs,
    required this.facilities,
    required this.reviews,
  });

  /// Salin data terbaru dari server ke objek ini (agar layar yang memegang objek ini ikut berubah).
  void applyFrom(Place o) {
    km = o.km;
    photoUrl = o.photoUrl;
    rating = o.rating;
    reviewCount = o.reviewCount;
    verified = o.verified;
    checked = o.checked;
    needs
      ..clear()
      ..addAll(o.needs);
    facilities
      ..clear()
      ..addAll(o.facilities);
    reviews
      ..clear()
      ..addAll(o.reviews);
  }

  int get broken => facilities.where((f) => f.cond == Cond.rusak).length;
  String get kmText => '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  String get ratingText => rating.toStringAsFixed(1).replaceAll('.', ',');
}

enum RStatus { dikirim, diverifikasi, diteruskan, selesai, ditolak }

class ReportItem {
  final int id;
  final String facility, place, desc, date, by;
  final int? placeId, facilityId;
  final String problem; // damaged | missing | other
  final String? photoUrl;
  RStatus status;
  String? note;
  ReportItem({
    this.placeId,
    this.facilityId,
    this.problem = 'damaged',
    this.photoUrl,
    required this.id,
    required this.facility,
    required this.place,
    required this.desc,
    required this.date,
    required this.by,
    required this.status,
    this.note,
  });
}

class PendingItem {
  final int id, placeId;
  final String type, place, by, date, desc;
  final Cond cond;
  final String? photoUrl;
  PendingItem({
    this.photoUrl,
    required this.id,
    required this.placeId,
    required this.type,
    required this.place,
    required this.by,
    required this.date,
    required this.desc,
    required this.cond,
  });
}

const _m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
String fmtDate(DateTime d) => '${d.day} ${_m[d.month - 1]}';

