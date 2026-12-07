import 'package:flutter/material.dart';

import '../announcement_store.dart';
import '../auth_service.dart';
import '../fw_kit.dart';
import '../models.dart';
import '../theme.dart';
import 'action_screens.dart';
import 'home_screen.dart';
import 'info_screens.dart';
import 'priority_screen.dart';
import 'start_screen.dart';

/// Dipakai main.dart untuk mode gelap (lihat catatan di jawaban).
final ValueNotifier<bool> darkMode = ValueNotifier(false);

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.role, this.userName});
  final UserRole role;
  final String? userName;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  bool get citizen => widget.role == UserRole.citizen;
  bool get firefighter => widget.role == UserRole.firefighter;

  void _go(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _openDetail() => _go(RouteDetailScreen(firefighter: firefighter));

  void _openAlarm() {
    if (!firefighter) return _openDetail();
    _go(
      AlarmScreen(
        onDetail: () {
          Navigator.pop(context);
          _openDetail();
        },
      ),
    );
  }

  void _menu(String v) {
    switch (v) {
      case 'prefs':
        _go(const PreferencesScreen());
      case 'history':
        _go(HistoryScreen(citizen: citizen));
      case 'settings':
        _go(const SettingsScreen());
      case 'logout':
        AuthService.signOut();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const StartScreen()),
          (_) => false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <(String, IconData, Widget)>[
      (
        'Beranda',
        Icons.home_outlined,
        HomeScreen(
          role: widget.role,
          userName: widget.userName,
          onDetail: _openDetail,
          onAlarm: _openAlarm,
          onReport: () => _go(const ReportScreen()),
          onAnnouncement: () => _go(const AnnouncementScreen()),
          onMenuSelect: _menu,
        ),
      ),
      if (!citizen)
        (
          'Prioritas',
          Icons.local_fire_department_outlined,
          PriorityScreen(onDetail: _openDetail),
        ),
      ('Udara', Icons.cloud_outlined, const AirScreen()),
      (
        'Notifikasi',
        Icons.notifications_none,
        NotificationsScreen(citizen: citizen, onOpen: _openDetail),
      ),
      if (citizen)
        ('Saran', Icons.shield_outlined, const AdviceScreen())
      else
        ('Perangkat', Icons.memory, DevicesScreen(canControl: firefighter)),
    ];

    return Scaffold(
      body: tabs[index].$3,
      floatingActionButton: citizen && index == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
              onPressed: () => _go(const ReportScreen()),
              icon: const Icon(Icons.local_fire_department),
              label: const Text('Lapor'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() {
          index = i;
          if (citizen && tabs[i].$1 == 'Notifikasi') {
            AnnouncementStore.instance.unread.value = 0;
          }
        }),
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              label: t.$1,
              icon: t.$1 == 'Notifikasi'
                  ? ValueListenableBuilder<int>(
                      valueListenable: AnnouncementStore.instance.unread,
                      builder: (_, n, _) =>
                          Badge(label: Text('${3 + n}'), child: Icon(t.$2)),
                    )
                  : Icon(t.$2),
            ),
        ],
      ),
    );
  }
}

// ───────── Preferensi & Pengaturan ─────────
class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});
  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Preferensi',
    children: [
      ValueListenableBuilder<bool>(
        valueListenable: darkMode,
        builder: (_, dark, _) => FwTile(
          icon: Icons.dark_mode,
          color: const Color(0xFF4858AB),
          bg: const Color(0xFFEEF0FF),
          title: 'Mode Gelap',
          sub: 'Nyaman digunakan pada malam hari',
          trailing: Switch(
            value: dark,
            activeThumbColor: AppColors.red,
            onChanged: (v) => darkMode.value = v,
          ),
        ),
      ),
    ],
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String lang = 'Indonesia';
  @override
  Widget build(BuildContext context) => FwPage(
    title: 'Pengaturan',
    children: [
      const FwHeading('Bahasa'),
      Wrap(
        spacing: 8,
        children: [
          for (final l in ['Indonesia', 'English'])
            ChoiceChip(
              label: Text(l),
              selected: lang == l,
              onSelected: (_) => setState(() => lang = l),
            ),
        ],
      ),
      const FwHeading('Ganti Lokasi'),
      const TextField(
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.place),
          hintText: 'Cari alamat atau wilayah pantau',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      FwButton('Simpan Lokasi', onPressed: () => Navigator.pop(context)),
    ],
  );
}
