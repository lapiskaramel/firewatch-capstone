enum UserRole { citizen, government, firefighter }

class FireEvent {
  const FireEvent({
    required this.location,
    required this.area,
    required this.priority,
    required this.time,
    required this.status,
  });

  final String location;
  final int area; // luas api dalam m²
  final String priority; // Tinggi / Sedang / Rendah
  final String time;
  final String status; // Baru / Ditangani / Selesai
}

/// Data contoh, sama dengan versi React. Nanti diganti data dari Firebase.
const sampleEvents = [
  FireEvent(location: 'Hutan Lindung Bukit Barisan', area: 2450, priority: 'Tinggi', time: '10 menit lalu', status: 'Baru'),
  FireEvent(location: 'Taman Nasional Way Kambas', area: 1280, priority: 'Tinggi', time: '28 menit lalu', status: 'Ditangani'),
  FireEvent(location: 'Hutan Register 38', area: 640, priority: 'Sedang', time: '1 jam lalu', status: 'Ditangani'),
  FireEvent(location: 'Kawasan Hutan Sukadana', area: 180, priority: 'Rendah', time: '3 jam lalu', status: 'Selesai'),
];

/// 2450 -> "2.450"
String formatArea(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}
