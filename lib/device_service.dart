import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class DeviceReading {
  const DeviceReading({
    required this.temp,
    required this.tempOk,
    required this.smokePct,
    required this.fire,
    required this.level,
    required this.pump,
    required this.rssi,
    required this.tsMs,
    required this.gpsOk,
    required this.lat,
    required this.lng,
    required this.alt,
    required this.sats,
  });
  final double temp;
  final bool tempOk, fire, pump, gpsOk;
  final int smokePct, level, rssi, tsMs, sats;
  final double lat, lng, alt;

  /// Ada koordinat terakhir yang valid (walau GPS sedang kehilangan sinyal).
  bool get hasLocation => lat != 0 || lng != 0;

  /// Online jika data terakhir < 30 detik (waktu dibandingkan dengan jam SERVER Firebase).
  bool get online => DeviceService.nowMs - tsMs < 30000;
  String get levelLabel => level == 2 ? 'Bahaya' : level == 1 ? 'Waspada' : 'Aman';
  String get levelTone => level == 2 ? 'red' : level == 1 ? 'yellow' : 'green';

  String get ago {
    final s = ((DeviceService.nowMs - tsMs) / 1000).round();
    if (s < 0) return 'baru saja';
    if (s < 60) return '$s dtk lalu';
    if (s < 3600) return '${s ~/ 60} mnt lalu';
    return '${s ~/ 3600} jam lalu';
  }

  static DeviceReading? fromValue(Object? v) {
    if (v is! Map) return null;
    num n(String k, [num d = 0]) => (v[k] is num) ? v[k] as num : d;
    bool b(String k) => v[k] == true;
    return DeviceReading(
      temp: n('temp').toDouble(),
      tempOk: b('tempOk'),
      smokePct: n('smokePct').round(),
      fire: b('fire'),
      level: n('level').round(),
      pump: b('pump'),
      rssi: n('rssi').round(),
      tsMs: n('ts').round(),
      gpsOk: b('gpsOk'),
      lat: n('lat').toDouble(),
      lng: n('lng').toDouble(),
      alt: n('alt').toDouble(),
      sats: n('sats').round(),
    );
  }
}

class DeviceService {
  /// URL database dipasang eksplisit: database Anda ada di region Singapura (asia-southeast1),
  /// sehingga FirebaseDatabase.instance bawaan bisa salah alamat.
  static const databaseUrl = 'https://firewatch-49e18-default-rtdb.asia-southeast1.firebasedatabase.app';
  static final FirebaseDatabase _db = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: databaseUrl);

  static int _offset = 0; // selisih jam HP terhadap jam server
  static bool _offsetStarted = false;
  static int get nowMs => DateTime.now().millisecondsSinceEpoch + _offset;

  static void _ensureOffset() {
    if (_offsetStarted) return;
    _offsetStarted = true;
    _db.ref('.info/serverTimeOffset').onValue.listen((e) {
      final v = e.snapshot.value;
      if (v is num) _offset = v.toInt();
    }, onError: (_) {});
  }

  /// Data terbaru alat. Diulang tiap 5 detik supaya "online/offline" dan "x detik lalu" ikut berubah
  /// walau alat berhenti mengirim.
  static Stream<DeviceReading?> watch(String id) {
    _ensureOffset();
    late final StreamController<DeviceReading?> c;
    StreamSubscription? sub;
    Timer? timer;
    DeviceReading? last;
    c = StreamController<DeviceReading?>(
      onListen: () {
        sub = _db.ref('telemetry/$id').onValue.listen(
          (e) {
            last = DeviceReading.fromValue(e.snapshot.value);
            c.add(last);
          },
          onError: c.addError,
        );
        timer = Timer.periodic(const Duration(seconds: 5), (_) => c.add(last));
      },
      onCancel: () {
        sub?.cancel();
        timer?.cancel();
      },
    );
    return c.stream;
  }

  /// Hanya akun pemadam yang lolos aturan database.
  static Future<void> setPump(String id, bool on) => _db.ref('commands/$id/pump').set(on);

  /// Alat membaca perintah tiap ~3 detik, jadi tahan 4 detik lalu reset.
  static Future<void> testAlarm(String id) async {
    final r = _db.ref('commands/$id/testAlarm');
    await r.set(true);
    await Future.delayed(const Duration(seconds: 4));
    await r.set(false);
  }
}

String deviceErrorText(Object? e) {
  final s = e.toString();
  if (s.contains('permission')) {
    return 'izin ditolak. Pastikan akun ini punya peran di Realtime Database (roles/<UID>) dan Rules sudah dipublish.';
  }
  return s;
}
