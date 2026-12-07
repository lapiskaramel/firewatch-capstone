import 'package:flutter/foundation.dart';

/// Pengumuman dari pemerintah daerah untuk warga.
class Announcement {
  const Announcement({
    required this.type,
    required this.title,
    required this.body,
    required this.areas,
    required this.sentAt,
  });
  final String type; // Imbauan / Peringatan Evakuasi / Larangan Membakar Lahan
  final String title, body;
  final List<String> areas; // kosong = seluruh wilayah
  final DateTime sentAt;

  bool get allAreas => areas.isEmpty;
  String get areaLabel => allAreas ? 'Seluruh wilayah' : areas.join(', ');
  String get badgeLabel => type == 'Larangan Membakar Lahan'
      ? 'Larangan'
      : type == 'Peringatan Evakuasi'
          ? 'Evakuasi'
          : 'Imbauan';
  String get tone => type == 'Imbauan' ? 'orange' : 'red';
}

/// Penyimpanan sementara di memori (hilang saat aplikasi ditutup).
/// Nanti diganti Firestore: add() menulis dokumen, items dari snapshots().
class AnnouncementStore {
  AnnouncementStore._();
  static final instance = AnnouncementStore._();

  /// Alamat warga yang sedang login (desa, kecamatan, kabupaten), diisi dari Data Warga.
  String citizenArea = '';

  final ValueNotifier<int> unread = ValueNotifier(0);
  final ValueNotifier<List<Announcement>> items = ValueNotifier(_seed());

  void add(Announcement a) {
    items.value = [a, ...items.value];
    unread.value++;
  }

  /// Pengumuman yang berlaku untuk wilayah warga saat ini.
  List<Announcement> forCitizen(List<Announcement> all) {
    final c = citizenArea.toLowerCase();
    return all.where((a) => a.allAreas || a.areas.any((t) => c.contains(t.toLowerCase()))).toList();
  }

  static List<Announcement> _seed() {
    final n = DateTime.now();
    return [
      Announcement(
        type: 'Larangan Membakar Lahan',
        title: 'Hindari pembakaran lahan',
        body: 'Dilarang membakar lahan di seluruh wilayah. Pelanggar akan ditindak.',
        areas: const [],
        sentAt: DateTime(n.year, n.month, n.day, 9, 15),
      ),
      Announcement(
        type: 'Imbauan',
        title: 'Waspada asap tebal',
        body: 'Kurangi aktivitas di luar ruangan dan gunakan masker.',
        areas: const ['Way Jepara'],
        sentAt: DateTime(n.year, n.month, n.day).subtract(const Duration(hours: 7, minutes: 20)),
      ),
      Announcement(
        type: 'Imbauan',
        title: 'Imbauan penggunaan masker',
        body: 'Gunakan masker saat kualitas udara menurun.',
        areas: const ['Sukadana'],
        sentAt: DateTime(n.year, 6, 22, 10, 30),
      ),
    ];
  }
}

String whenLabel(DateTime t) {
  final n = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final diff = DateTime(n.year, n.month, n.day).difference(DateTime(t.year, t.month, t.day)).inDays;
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  final day = diff == 0 ? 'Hari ini' : diff == 1 ? 'Kemarin' : '${t.day} ${m[t.month - 1]}';
  return '$day, ${two(t.hour)}.${two(t.minute)} WIB';
}
