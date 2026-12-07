import 'package:flutter/material.dart';

import '../announcement_store.dart';

import 'package:latlong2/latlong.dart';

import '../device_service.dart';
import '../fire_map.dart';
import '../route_map.dart';
import '../fw_kit.dart';
import '../theme.dart';

// ───────────── Laporan Warga ─────────────
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String kind = 'Api';

  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Laporkan Api atau Asap',
    subtitle: 'Bantu petugas merespons lebih cepat',
    children: [
      // TODO: sambungkan ke image_picker untuk foto sungguhan
      Container(
        height: 140,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8F6),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE19B94)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.photo_camera, color: AppColors.red, size: 28),
            SizedBox(height: 6),
            Text(
              'Ambil atau Unggah Foto',
              style: TextStyle(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Foto membantu proses verifikasi petugas',
              style: TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ],
        ),
      ),
      const FwHeading('Jenis Laporan'),
      Wrap(
        spacing: 8,
        children: [
          for (final k in ['Api', 'Asap', 'Keduanya'])
            ChoiceChip(
              label: Text(k),
              selected: kind == k,
              selectedColor: const Color(0xFFFFF3F0),
              onSelected: (_) => setState(() => kind = k),
            ),
        ],
      ),
      const FwHeading('Deskripsi singkat (opsional)'),
      const TextField(
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Jelaskan kondisi yang Anda lihat...',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
      ),
      const FwHeading(
        'Lokasi Otomatis',
        trailing: FwBadge('GPS Aktif', tone: 'green'),
      ),
      const FwTile(
        icon: Icons.place,
        title: 'Desa Sukadana, Lampung Timur',
        sub: '-5.06421, 105.53918',
      ),
      const SizedBox(height: 6),
      FwButton(
        'Kirim Laporan',
        icon: Icons.local_fire_department,
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ReportSuccessScreen()),
          );
        },
      ),
    ],
  );
}

class ReportSuccessScreen extends StatelessWidget {
  const ReportSuccessScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bg,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Spacer(),
            const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFFE3F6EC),
              child: Icon(Icons.check, size: 40, color: AppColors.green),
            ),
            const SizedBox(height: 28),
            const Text(
              'Laporan terkirim',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Menunggu verifikasi petugas. Kami akan memberi tahu Anda melalui notifikasi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 24),
            const FwCard(
              child: Text(
                'ID LAPORAN  #WGR-2406-018',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Spacer(),
            FwButton(
              'Kembali ke Beranda',
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            ),
          ],
        ),
      ),
    ),
  );
}

// ───────────── Pengumuman Pemkab ─────────────
class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});
  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  String type = 'Imbauan';
  bool all = true;
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _area = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _area.dispose();
    super.dispose();
  }

  void _send() {
    final title = _title.text.trim(), body = _body.text.trim();
    final areas = all
        ? <String>[]
        : _area.text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
    final err = title.isEmpty
        ? 'Judul wajib diisi'
        : body.isEmpty
        ? 'Isi pesan wajib diisi'
        : (!all && areas.isEmpty)
        ? 'Isi kecamatan atau desa tujuan'
        : null;
    final messenger = ScaffoldMessenger.of(context);
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    AnnouncementStore.instance.add(
      Announcement(
        type: type,
        title: title,
        body: body,
        areas: areas,
        sentAt: DateTime.now(),
      ),
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          all
              ? 'Pengumuman terkirim ke seluruh warga'
              : 'Pengumuman terkirim ke ${areas.join(', ')}',
        ),
      ),
    );
    Navigator.pop(context);
  }

  InputDecoration _dec(String hint, {IconData? icon}) => InputDecoration(
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: const OutlineInputBorder(),
  );

  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Buat Pengumuman',
    subtitle: 'Kirim informasi resmi ke warga',
    actions: [
      TextButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AnnouncementHistoryScreen()),
        ),
        icon: const Icon(Icons.history, size: 16),
        label: const Text('Riwayat'),
      ),
    ],
    children: [
      const FwHeading('Jenis Pengumuman'),
      Wrap(
        spacing: 8,
        children: [
          for (final t in [
            'Imbauan',
            'Peringatan Evakuasi',
            'Larangan Membakar Lahan',
          ])
            ChoiceChip(
              label: Text(t),
              selected: type == t,
              onSelected: (_) => setState(() => type = t),
            ),
        ],
      ),
      const FwHeading('Judul'),
      TextField(
        controller: _title,
        textCapitalization: TextCapitalization.sentences,
        decoration: _dec('Masukkan judul pengumuman'),
      ),
      const FwHeading('Isi pesan'),
      TextField(
        controller: _body,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: _dec('Tulis pesan untuk warga...'),
      ),
      const FwHeading('Wilayah Tujuan'),
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Semua Wilayah'),
            selected: all,
            onSelected: (_) => setState(() => all = true),
          ),
          ChoiceChip(
            label: const Text('Pilih Wilayah'),
            selected: !all,
            onSelected: (_) => setState(() => all = false),
          ),
        ],
      ),
      if (!all) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _area,
          decoration: _dec('Contoh: Sukadana, Way Jepara', icon: Icons.place),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 4, left: 2),
          child: Text(
            'Pisahkan dengan koma. Dicocokkan dengan desa, kecamatan, atau kabupaten warga.',
            style: TextStyle(fontSize: 10, color: AppColors.muted),
          ),
        ),
      ],
      const SizedBox(height: 16),
      FwButton(
        'Kirim ke Warga',
        icon: Icons.notifications_active,
        onPressed: _send,
      ),
    ],
  );
}

class AnnouncementHistoryScreen extends StatelessWidget {
  const AnnouncementHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<List<Announcement>>(
        valueListenable: AnnouncementStore.instance.items,
        builder: (_, list, _) => FwPage(
          title: 'Riwayat Pengumuman',
          subtitle: 'Pengumuman yang telah dikirim',
          children: [
            for (final a in list)
              FwTile(
                icon: Icons.campaign,
                title: a.title,
                sub: '${a.areaLabel} • ${whenLabel(a.sentAt)}',
                trailing: FwBadge(a.badgeLabel, tone: a.tone),
              ),
          ],
        ),
      );
}

// ───────────── Rute & Detail Kejadian ─────────────
class RouteDetailScreen extends StatefulWidget {
  const RouteDetailScreen({super.key, this.firefighter = false});
  final bool firefighter;
  @override
  State<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends State<RouteDetailScreen> {
  int step = 0;
  static const _labels = ['Dalam Perjalanan', 'Tiba di Lokasi', 'Api Padam'];

  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Rute ke Lokasi',
    subtitle: 'Rute tercepat tersedia',
    children: [
      FireMap(
        height: 240,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FireMapScreen()),
        ),
      ),
      const SizedBox(height: 12),
      const FwBadge('Prioritas Tinggi', tone: 'red'),
      const SizedBox(height: 6),
      const Text(
        'Hutan Lindung Bukit Barisan',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      const Text(
        'Jarak 8,4 km • Luas api 2.450 m² • Ketinggian 624 m',
        style: TextStyle(fontSize: 12, color: AppColors.muted),
      ),
      const Text(
        '-5.44782, 104.32891',
        style: TextStyle(fontSize: 12, color: AppColors.muted),
      ),
      const SizedBox(height: 10),
      const FwTile(
        icon: Icons.terrain,
        color: Color(0xFF7F5B00),
        bg: Color(0xFFFFF5D8),
        title: 'Medan curam / ada jurang di sekitar lokasi',
        sub: 'Kurangi kecepatan saat mendekati titik',
      ),
      FwButton(
        'Mulai Navigasi',
        icon: Icons.navigation,
        onPressed: () async {
          final nav = Navigator.of(context);
          DeviceReading? r;
          try {
            r = await DeviceService.watch('FW-001').first
                .timeout(const Duration(seconds: 3), onTimeout: () => null);
          } catch (_) {}
          final dest = (r != null && r.hasLocation)
              ? LatLng(r.lat, r.lng)
              : null; // pakai lokasi GPS alat bila ada
          nav.push(
            MaterialPageRoute(
              builder: (_) => dest != null
                  ? RouteMapScreen(destination: dest)
                  : const RouteMapScreen(),
            ),
          );
        },
      ),
      FwHeading(
        'Status Regu Pemadam',
        trailing: FwBadge(_labels[step], tone: step == 2 ? 'green' : 'orange'),
      ),
      FwCard(
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: i <= step
                              ? AppColors.green
                              : const Color(0xFFE4E8EB),
                          child: (i < step || step == 2)
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: i <= step
                                        ? Colors.white
                                        : AppColors.muted,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _labels[i],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (widget.firefighter && step < 2) ...[
              const SizedBox(height: 12),
              FwButton(
                'Konfirmasi: ${_labels[step + 1]}',
                outline: true,
                onPressed: () => setState(() => step++),
              ),
            ],
          ],
        ),
      ),
      FwHeading(
        'Catatan Lapangan',
        trailing: widget.firefighter ? null : const FwBadge('Hanya lihat'),
      ),
      if (widget.firefighter) ...[
        const TextField(
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Tulis kondisi lapangan...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        FwButton('Tambah Catatan', onPressed: () {}),
        const SizedBox(height: 10),
      ],
      const FwTile(
        icon: Icons.person,
        color: AppColors.blue,
        bg: Color(0xFFE7EEF7),
        title: 'Andi Rahman • Regu 2',
        sub: 'Tim menuju sisi timur. Akses cukup curam, unit air sudah mendekat.\nHari ini, 14.46 WIB',
      ),
    ],
  );
}

// ───────────── Alarm Darurat ─────────────
class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key, required this.onDetail});
  final VoidCallback onDetail;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -.6),
          radius: 1.2,
          colors: [Color(0xFFF65543), Color(0xFFC91D15), Color(0xFFA8140E)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
              const Spacer(),
              const CircleAvatar(
                radius: 48,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.local_fire_department,
                  size: 52,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ALARM DARURAT',
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 2,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'BAHAYA KEBAKARAN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tiga kriteria bahaya terpenuhi.\nPenyiraman otomatis telah aktif.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFFFD8D4), height: 1.5),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0x557F120D),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'LOKASI\nHutan Lindung Bukit Barisan\n-5.44782, 104.32891 • 624 m',
                  style: TextStyle(color: Colors.white, height: 1.5),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.red,
                  ),
                  onPressed: onDetail,
                  child: const Text(
                    'Lihat Detail Kejadian',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
