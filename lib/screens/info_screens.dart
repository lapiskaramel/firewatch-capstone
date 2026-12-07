import 'package:flutter/material.dart';

import '../announcement_store.dart';
import '../device_service.dart';
import '../fw_kit.dart';
import '../theme.dart';

const _amber = Color(0xFF9C7100);
const _amberBg = Color(0xFFFFF5D5);

// ───────────── Notifikasi ─────────────
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.citizen = false, this.onOpen});
  final bool citizen;
  final VoidCallback? onOpen;

  static const _items = [
    (
      'Bahaya',
      'Hutan Lindung Bukit Barisan',
      '-5.44782, 104.32891 • 624 m',
      '10 menit lalu',
      '3 kriteria terpenuhi • Penyiraman aktif',
    ),
    (
      'Waspada',
      'Hutan Register 38',
      '-5.21940, 104.51732 • 412 m',
      '1 jam lalu',
      'Api kecil, belum menyebar',
    ),
    (
      'Waspada',
      'Kawasan Hutan Sukadana',
      '-5.06421, 105.53918 • 86 m',
      '3 jam lalu',
      'Kepekatan asap meningkat',
    ),
  ];

  @override
  Widget build(
    BuildContext context,
  ) => ValueListenableBuilder<List<Announcement>>(
    valueListenable: AnnouncementStore.instance.items,
    builder: (_, all, _) {
      final ann = citizen
          ? AnnouncementStore.instance.forCitizen(all)
          : <Announcement>[];
      return FwPage(
        title: 'Notifikasi',
        subtitle: 'Pemberitahuan terbaru',
        children: [
          for (final a in ann)
            FwTile(
              icon: Icons.campaign,
              color: const Color(0xFFC6531E),
              bg: const Color(0xFFFFF0E6),
              title: a.title,
              sub: 'Pengumuman Pemerintah • ${whenLabel(a.sentAt)}\n${a.body}',
              trailing: FwBadge(a.badgeLabel, tone: a.tone),
            ),
          for (final n in _items)
            FwTile(
              icon: n.$1 == 'Bahaya'
                  ? Icons.local_fire_department
                  : Icons.notifications_active,
              color: n.$1 == 'Bahaya' ? AppColors.red : _amber,
              bg: n.$1 == 'Bahaya' ? const Color(0xFFFFEBE9) : _amberBg,
              title: n.$2,
              sub: '${n.$5}\n${n.$3} • ${n.$4}',
              trailing: FwBadge(
                n.$1,
                tone: n.$1 == 'Bahaya' ? 'red' : 'yellow',
              ),
              onTap: citizen ? null : onOpen,
            ),
        ],
      );
    },
  );
}

// ───────────── Kualitas Udara ─────────────
class AirScreen extends StatelessWidget {
  const AirScreen({super.key});

  static const _regions = [
    ('Kec. Way Jepara', '156', 'Tidak Sehat', 'red', AppColors.red),
    ('Desa Sukadana', '112', 'Tidak Sehat', 'orange', AppColors.orange),
    ('Kec. Labuhan Ratu', '78', 'Sedang', 'yellow', AppColors.yellow),
    ('Kec. Braja Selebah', '42', 'Baik', 'green', AppColors.green),
  ];

  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Kualitas Udara',
    subtitle: 'Pemantauan sensor FireWatch',
    children: [
      FwCard(
        color: const Color(0xFFFFF7DA),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'KUALITAS UDARA DI LOKASI ANDA',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8A721F),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: const [
                      Text(
                        '72',
                        style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF997100),
                        ),
                      ),
                      SizedBox(width: 10),
                      FwBadge('Sedang', tone: 'yellow'),
                    ],
                  ),
                  const Text(
                    'Kelompok sensitif disarankan mengurangi aktivitas berat di luar ruangan.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7B7150),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.yellow,
              child: Icon(Icons.cloud, color: Colors.white),
            ),
          ],
        ),
      ),
      const FwHeading('Detail Polutan'),
      Row(
        children: const [
          Expanded(child: _Stat('PM2.5', '28', 'µg/m³')),
          SizedBox(width: 8),
          Expanded(child: _Stat('PM10', '64', 'µg/m³')),
          SizedBox(width: 8),
          Expanded(child: _Stat('CO', '1,2', 'mg/m³')),
        ],
      ),
      const FwHeading('Kualitas Udara per Daerah'),
      for (final r in _regions)
        FwCard(
          child: Row(
            children: [
              Container(
                width: 4,
                height: 32,
                decoration: BoxDecoration(
                  color: r.$5,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.$1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'Indeks kualitas udara',
                      style: TextStyle(fontSize: 10, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Text(
                r.$2,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              FwBadge(r.$3, tone: r.$4),
            ],
          ),
        ),
      const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Diperbarui 2 menit lalu • Sumber: Sensor FireWatch',
            style: TextStyle(fontSize: 10, color: AppColors.muted),
          ),
        ),
      ),
    ],
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.unit);
  final String label, value, unit;
  @override
  Widget build(BuildContext context) => FwCard(
    margin: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        Text(unit, style: const TextStyle(fontSize: 9, color: AppColors.muted)),
      ],
    ),
  );
}

// ───────────── Saran Keselamatan ─────────────
class AdviceScreen extends StatelessWidget {
  const AdviceScreen({super.key});

  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Saran Keselamatan',
    subtitle: 'Panduan untuk warga',
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E815A), Color(0xFF2FAE79)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: const [
            Icon(Icons.shield, color: Colors.white, size: 30),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tetap aman dan siaga\nIkuti panduan saat ada kebakaran atau kualitas udara memburuk.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const FwTile(
        icon: Icons.local_fire_department,
        title: '1. Jauhi area kebakaran',
        sub: 'Jangan mendekati titik api dan biarkan akses petugas tetap terbuka.',
      ),
      const FwTile(
        icon: Icons.masks,
        title: '2. Gunakan masker',
        sub: 'Pakai masker saat asap tercium atau kualitas udara menurun.',
      ),
      const FwTile(
        icon: Icons.notifications_active,
        title: '3. Ikuti arahan petugas',
        sub: 'Pantau notifikasi FireWatch dan ikuti instruksi evakuasi.',
      ),
      const FwHeading('Kontak Darurat'),
      Row(
        children: [
          Expanded(
            child: FwButton(
              'Darurat 112',
              icon: Icons.call,
              outline: true,
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FwButton(
              'Pemadam 113',
              icon: Icons.local_fire_department,
              onPressed: () {},
            ),
          ),
        ],
      ),
    ],
  );
}

// ───────────── Perangkat ─────────────
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key, this.canControl = false});
  final bool canControl;

  static const _devices = [
    ('FW-001', 'Bukit Barisan • Sektor A', true, '32°C • Asap 12%'),
    ('FW-017', 'Hutan Register 38', true, '48°C • Asap 62%'),
    ('FW-024', 'Way Kambas • Pos Timur', true, '29°C • Asap 8%'),
    ('FW-031', 'Sukadana • Sektor C', false, 'Terakhir 2 jam lalu'),
  ];

  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Perangkat',
    subtitle: '42 dari 45 alat aktif',
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF174B39), Color(0xFF237B5A)],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  '93%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Kesehatan jaringan',
                  style: TextStyle(color: Color(0xFFC9E6DA), fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const LinearProgressIndicator(
                value: .93,
                minHeight: 6,
                backgroundColor: Color(0x33FFFFFF),
                color: Color(0xFF6DE3AB),
              ),
            ),
          ],
        ),
      ),
      _LiveDeviceTile(canControl: canControl),
      for (final d in _devices.skip(1))
        FwTile(
          icon: Icons.memory,
          color: d.$3 ? AppColors.green : const Color(0xFF87919A),
          bg: d.$3 ? const Color(0xFFE8F6F0) : const Color(0xFFEEF1F3),
          title: d.$1,
          sub: '${d.$2}\n${d.$4}',
          trailing: FwBadge(
            d.$3 ? 'Aktif' : 'Nonaktif',
            tone: d.$3 ? 'green' : 'gray',
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DeviceDetailScreen(canControl: canControl, deviceId: d.$1),
            ),
          ),
        ),
    ],
  );
}

class _LiveDeviceTile extends StatelessWidget {
  const _LiveDeviceTile({required this.canControl});
  final bool canControl;
  @override
  Widget build(BuildContext context) => StreamBuilder<DeviceReading?>(
    stream: DeviceService.watch('FW-001'),
    builder: (_, snap) {
      final r = snap.data;
      final online = r?.online ?? false;
      return FwTile(
        icon: Icons.memory,
        color: online ? AppColors.green : const Color(0xFF87919A),
        bg: online ? const Color(0xFFE8F6F0) : const Color(0xFFEEF1F3),
        title: 'FW-001',
        sub: r == null
            ? 'Belum ada data dari alat'
            : 'Bukit Barisan • Sektor A\n${r.tempOk ? '${r.temp.toStringAsFixed(1)}°C' : 'Sensor suhu error'} • Asap ${r.smokePct}% • ${r.ago}',
        trailing: FwBadge(
          online ? r!.levelLabel : 'Offline',
          tone: online ? r!.levelTone : 'gray',
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DeviceDetailScreen(canControl: canControl),
          ),
        ),
      );
    },
  );
}

class DeviceDetailScreen extends StatelessWidget {
  const DeviceDetailScreen({
    super.key,
    required this.canControl,
    this.deviceId = 'FW-001',
  });
  final bool canControl;
  final String deviceId;

  Future<void> _confirm(
    BuildContext context,
    String title,
    String msg,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Text(msg, style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Ya, kirim'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await action();
      messenger.showSnackBar(
        const SnackBar(content: Text('Perintah dikirim ke alat')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengirim perintah: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<DeviceReading?>(
    stream: DeviceService.watch(deviceId),
    builder: (context, snap) {
      final r = snap.data;
      final online = r?.online ?? false;
      return FwPage(
        title: 'Sensor $deviceId',
        subtitle: 'ID $deviceId',
        children: [
          FwTile(
            icon: Icons.memory,
            color: online ? AppColors.green : const Color(0xFF87919A),
            bg: online ? const Color(0xFFE8F6F0) : const Color(0xFFEEF1F3),
            title: 'Sensor $deviceId',
            sub: 'Bukit Barisan • Sektor A',
            trailing: FwBadge(
              online ? 'Online' : 'Offline',
              tone: online ? 'green' : 'gray',
            ),
          ),
          if (r == null)
            const FwCard(
              child: Text(
                'Belum ada data dari alat ini. Pastikan ESP32 menyala dan terhubung WiFi.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(child: _Stat('Status', r.levelLabel, '')),
                const SizedBox(width: 8),
                Expanded(child: _Stat('Sinyal', '${r.rssi} dBm', '')),
                const SizedBox(width: 8),
                Expanded(child: _Stat('Data terakhir', r.ago, '')),
              ],
            ),
            const FwHeading('Pembacaan Saat Ini'),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    'Suhu',
                    r.tempOk ? '${r.temp.toStringAsFixed(1)}°C' : 'Error',
                    '',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _Stat('Asap', '${r.smokePct}%', '')),
                const SizedBox(width: 8),
                Expanded(
                  child: _Stat('Api', r.fire ? 'Terdeteksi' : 'Tidak ada', ''),
                ),
              ],
            ),
            const FwHeading('Sistem Penyiram'),
            FwCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pompa: ${r.pump ? 'Aktif' : 'Nonaktif'}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  FwBadge(
                    r.pump ? 'Menyiram' : 'Siaga',
                    tone: r.pump ? 'blue' : 'green',
                  ),
                ],
              ),
            ),
          ],
          const FwHeading('Lokasi Perangkat'),
          FwCard(
            child: Text(
              (r != null && r.hasLocation)
                  ? 'Lat ${r.lat.toStringAsFixed(5)}  •  Long ${r.lng.toStringAsFixed(5)}  •  Tinggi ${r.alt.round()} m\n${r.gpsOk ? 'GPS fix • ${r.sats} satelit' : 'GPS belum mendapat sinyal (menampilkan lokasi terakhir)'}'
                  : 'Menunggu sinyal GPS. Taruh modul di tempat terbuka.',
              style: const TextStyle(fontSize: 12, height: 1.5),
            ),
          ),
          if (canControl) ...[
            const SizedBox(height: 4),
            FwButton(
              'Uji Alarm',
              icon: Icons.notifications_active,
              outline: true,
              onPressed: () => _confirm(
                context,
                'Uji alarm',
                'Buzzer alat akan berbunyi selama 2 detik.',
                () => DeviceService.testAlarm(deviceId),
              ),
            ),
            const SizedBox(height: 8),
            FwButton(
              (r?.pump ?? false) ? 'Matikan Pompa' : 'Nyalakan Pompa Manual',
              icon: Icons.water_drop,
              onPressed: () {
                final on = !(r?.pump ?? false);
                _confirm(
                  context,
                  on ? 'Nyalakan pompa?' : 'Matikan pompa?',
                  on
                      ? 'Pompa akan menyiram hingga dimatikan atau batas waktu 3 menit.'
                      : 'Pompa akan dimatikan.',
                  () => DeviceService.setPump(deviceId, on),
                );
              },
            ),
          ],
        ],
      );
    },
  );
}

// ───────────── Riwayat ─────────────
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.citizen = false});
  final bool citizen;

  @override
  Widget build(BuildContext context) => FwPage(
    title: citizen ? 'Riwayat Notifikasi' : 'Riwayat Kejadian',
    subtitle: citizen
        ? 'Peringatan yang pernah diterima'
        : 'Kejadian yang telah selesai',
    children: [
      const FwTile(
        icon: Icons.history,
        color: AppColors.muted,
        bg: Color(0xFFEEF1F3),
        title: '1–24 Juni 2025',
        sub: 'Rentang tanggal',
      ),
      if (!citizen) ...[
        Row(
          children: const [
            Expanded(child: _Stat('Kejadian selesai', '18', '')),
            SizedBox(width: 8),
            Expanded(child: _Stat('Total area terbakar', '7.840 m²', '')),
          ],
        ),
        const SizedBox(height: 10),
        FwButton('Ekspor Laporan', outline: true, onPressed: () {}),
        const SizedBox(height: 10),
      ],
      FwTile(
        icon: Icons.check,
        color: Colors.white,
        bg: AppColors.green,
        title: 'Kawasan Hutan Sukadana',
        sub: citizen
            ? '18 Jun • Bahaya • Diterima pukul 14.32'
            : '18 Jun • 180 m² • Selesai dalam 42 menit',
      ),
      const FwTile(
        icon: Icons.check,
        color: Colors.white,
        bg: AppColors.green,
        title: 'Way Kambas • Pos Utara',
        sub: '12 Jun • 420 m² • Selesai dalam 1j 15m',
      ),
      const FwTile(
        icon: Icons.check,
        color: Colors.white,
        bg: AppColors.green,
        title: 'Hutan Register 38',
        sub: '05 Jun • 95 m² • Selesai dalam 28 menit',
      ),
    ],
  );
}
