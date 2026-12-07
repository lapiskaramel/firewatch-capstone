import 'package:flutter/material.dart';
import '../announcement_store.dart';
import '../device_service.dart';
import '../fire_map.dart';
import '../fw_kit.dart';
import '../models.dart';
import '../theme.dart';
import 'info_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.role,
    this.userName,
    required this.onDetail,
    required this.onAlarm,
    required this.onReport,
    required this.onAnnouncement,
    required this.onMenuSelect,
  });

  final UserRole role;
  final String? userName;
  final VoidCallback onDetail, onAlarm, onReport, onAnnouncement;
  final void Function(String) onMenuSelect;

  @override
  Widget build(BuildContext context) {
    final citizen = role == UserRole.citizen;
    return FwPage(
      title: citizen
          ? 'Halo, ${(userName == null || userName!.isEmpty) ? 'Warga' : userName}'
          : role == UserRole.government
              ? 'Ringkasan Wilayah Lampung'
              : 'Selamat pagi, Komandan',
      subtitle: 'Lampung • Selasa, 24 Juni',
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_horiz),
          onSelected: onMenuSelect,
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'prefs', child: Text('Preferensi')),
            PopupMenuItem(value: 'history', child: Text('Riwayat')),
            PopupMenuItem(value: 'settings', child: Text('Pengaturan')),
            PopupMenuItem(value: 'logout', child: Text('Keluar')),
          ],
        ),
      ],
      children: citizen ? _citizen(context) : _staff(context),
    );
  }

  // ───────── Warga ─────────
  List<Widget> _citizen(BuildContext context) => [
        const _LatestAnnouncement(),
        const FwHeading('Kondisi Terkini'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFBD2419), Color(0xFFED4D27)]),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: const [
              Icon(Icons.local_fire_department, color: Colors.white, size: 28),
              SizedBox(width: 10),
              Text('Kebakaran di daerah Anda', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            const Text('Hutan Lindung Bukit Barisan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            const Text('Terdeteksi 14.32 WIB, 12 menit lalu', style: TextStyle(color: Color(0xFFFFD7D1), fontSize: 11)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: const [
              _Chip('Luas api', '2.450 m²'),
              _Chip('Jarak dari Anda', '8,4 km'),
              _Chip('Penyiraman', 'Aktif'),
              _Chip('Penanganan', 'Baru'),
            ]),
          ]),
        ),
        const SizedBox(height: 10),
        FwCard(
          child: Row(children: const [
            Expanded(child: _Mini('Kualitas udara', '72 Sedang')),
            Expanded(child: _Mini('Suhu', '32°C')),
            Expanded(child: _Mini('Angin', '12 km/j TL')),
          ]),
        ),
        FwCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Saran Keselamatan', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.red)),
            const SizedBox(height: 8),
            for (final s in ['Jauhi area kebakaran dan akses petugas', 'Gunakan masker saat berada di luar', 'Ikuti arahan petugas dan pemerintah setempat'])
              Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $s', style: const TextStyle(fontSize: 12, color: AppColors.muted))),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: FwButton('Hubungi 112', icon: Icons.call, outline: true, onPressed: () {})),
              const SizedBox(width: 8),
              Expanded(child: FwButton('Pemadam 113', icon: Icons.local_fire_department, outline: true, onPressed: () {})),
            ]),
          ]),
        ),
        const FwHeading('Kejadian Terbaru di Sekitar'),
        for (final e in sampleEvents.take(3))
          FwTile(
            icon: Icons.local_fire_department,
            title: e.location,
            sub: '${e.time} • sekitar ${e.area > 1000 ? '8,4' : '14,2'} km',
            trailing: FwBadge(e.status, tone: e.status == 'Baru' ? 'red' : 'orange'),
          ),
        const FwHeading('Peta Kebakaran Sekitar'),
        FireMap(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FireMapScreen()))),
        FwHeading('Laporan Saya', trailing: TextButton(onPressed: onReport, child: const Text('Buat laporan'))),
        const FwTile(icon: Icons.cloud, color: Color(0xFFA87500), bg: Color(0xFFFFF1D8), title: 'Asap di lahan kosong', sub: 'Hari ini, 13.18 • Sukadana', trailing: FwBadge('Menunggu', tone: 'yellow')),
        const FwTile(icon: Icons.local_fire_department, title: 'Api kecil dekat kebun', sub: '22 Jun, 17.42 • Sukadana', trailing: FwBadge('Terverifikasi', tone: 'green')),
        const FwTile(icon: Icons.cloud, color: AppColors.muted, bg: Color(0xFFEEF1F3), title: 'Asap pembakaran sampah', sub: '18 Jun, 09.10 • Pasar Lama', trailing: FwBadge('Ditolak', tone: 'gray')),
        const SizedBox(height: 70),
      ];

  // ───────── Pemadam & Pemerintah ─────────
  List<Widget> _staff(BuildContext context) => [
        if (role == UserRole.government)
          FwTile(
            icon: Icons.campaign,
            color: Colors.white,
            bg: AppColors.blue,
            title: 'Pengumuman ke Warga',
            sub: 'Kirim imbauan atau peringatan wilayah',
            trailing: TextButton(onPressed: onAnnouncement, child: const Text('Buat')),
            onTap: onAnnouncement,
          ),
        if (role == UserRole.firefighter)
          FwCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
                Text('Laporan Warga Masuk', style: TextStyle(fontWeight: FontWeight.w700)),
                FwBadge('2 belum diverifikasi', tone: 'yellow'),
              ]),
              const SizedBox(height: 10),
              const Text('Asap tebal dekat kebun', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Text('Sukadana • 6 menit lalu • 4,2 km', style: TextStyle(fontSize: 11, color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(children: [
                FilledButton(onPressed: () {}, style: FilledButton.styleFrom(backgroundColor: AppColors.green), child: const Text('Verifikasi')),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: () {}, child: const Text('Tolak')),
              ]),
              const SizedBox(height: 6),
              const Text('Laporan terverifikasi otomatis masuk Daftar Prioritas.', style: TextStyle(fontSize: 10, color: AppColors.muted)),
            ]),
          ),
        const FwHeading('Ringkasan Sistem'),
        Row(children: [
          const Expanded(child: _Summary(Icons.memory, AppColors.green, '42', 'Perangkat aktif')),
          const SizedBox(width: 8),
          Expanded(child: _Summary(Icons.local_fire_department, AppColors.red, '2', 'Kebakaran aktif', onTap: onAlarm)),
          const SizedBox(width: 8),
          const Expanded(child: _Summary(Icons.cloud, Color(0xFFA87500), '156', 'AQI terburuk')),
        ]),
        const FwHeading('Peta Pemantauan'),
        FireMap(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FireMapScreen()))),
        FwHeading('Status Terbaru', trailing: const Text('● LANGSUNG', style: TextStyle(fontSize: 10, color: AppColors.red, fontWeight: FontWeight.w700))),
        _LiveStatusTile(canControl: role == UserRole.firefighter),
      ];
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
        width: 150,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: const Color(0x2EFFFFFF), borderRadius: BorderRadius.circular(9)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Color(0xFFFFD8D2), fontSize: 10)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      );
}

class _Mini extends StatelessWidget {
  const _Mini(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ]);
}

class _Summary extends StatelessWidget {
  const _Summary(this.icon, this.color, this.value, this.label, {this.onTap});
  final IconData icon;
  final Color color;
  final String value, label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => FwCard(
        margin: EdgeInsets.zero,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        ]),
      );
}

class _LatestAnnouncement extends StatelessWidget {
  const _LatestAnnouncement();
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<Announcement>>(
        valueListenable: AnnouncementStore.instance.items,
        builder: (_, all, _) {
          final list = AnnouncementStore.instance.forCitizen(all);
          if (list.isEmpty) return const SizedBox.shrink();
          final a = list.first;
          return FwTile(
            icon: Icons.campaign,
            color: const Color(0xFFC6531E),
            bg: const Color(0xFFFFF0E6),
            title: a.title,
            sub: 'Pengumuman Pemerintah • ${whenLabel(a.sentAt)}\n${a.body}',
            trailing: FwBadge(a.badgeLabel, tone: a.tone),
          );
        },
      );
}

/// Status alat FW-001 yang sebenarnya, dari Firebase.
class _LiveStatusTile extends StatelessWidget {
  const _LiveStatusTile({required this.canControl});
  final bool canControl;
  @override
  Widget build(BuildContext context) => StreamBuilder<DeviceReading?>(
        stream: DeviceService.watch('FW-001'),
        builder: (_, snap) {
          final r = snap.data;
          final online = r?.online ?? false;
          final danger = online && r!.level == 2;
          return FwTile(
            icon: danger ? Icons.local_fire_department : Icons.memory,
            color: danger ? Colors.white : (online ? AppColors.green : const Color(0xFF87919A)),
            bg: danger ? AppColors.red : (online ? const Color(0xFFE8F6F0) : const Color(0xFFEEF1F3)),
            title: 'FW-001 • Bukit Barisan',
            sub: snap.hasError
                ? 'Gagal membaca: ${deviceErrorText(snap.error)}'
                : r == null
                    ? 'Belum ada data dari alat'
                    : '${r.tempOk ? '${r.temp.toStringAsFixed(1)}°C' : 'Suhu error'} • Asap ${r.smokePct}% • ${r.fire ? 'Api terdeteksi' : 'Tidak ada api'} • ${r.ago}',
            trailing: FwBadge(online ? r!.levelLabel : 'Offline', tone: online ? r!.levelTone : 'gray'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DeviceDetailScreen(canControl: canControl))),
          );
        },
      );
}
