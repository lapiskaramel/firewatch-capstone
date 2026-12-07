import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'citizen_data_screen.dart';
import 'login_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Color(0xFFFFF4F0)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandHeader(),
                    const SizedBox(height: 32),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Pilih akses Anda',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          const Text(
                            'Sesuaikan informasi dan fitur yang Anda perlukan',
                            style: TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                          const SizedBox(height: 16),
                          _AccessCard(
                            icon: Icons.groups_outlined,
                            iconBg: const Color(0xFFE9F6EF),
                            iconColor: AppColors.green,
                            title: 'Warga',
                            subtitle: 'Terima peringatan kebakaran di sekitar tempat tinggal',
                            onTap: () => _open(context, const CitizenDataScreen()),
                          ),
                          const SizedBox(height: 10),
                          _AccessCard(
                            icon: Icons.shield_outlined,
                            iconBg: const Color(0xFFFFEBE8),
                            iconColor: AppColors.red,
                            title: 'Pemadam Kebakaran',
                            subtitle: 'Akses penanganan insiden, perlu login',
                            onTap: () => _open(context, const LoginScreen(role: UserRole.firefighter)),
                          ),
                          const SizedBox(height: 10),
                          _AccessCard(
                            icon: Icons.apartment_outlined,
                            iconBg: const Color(0xFFE8F0FF),
                            iconColor: const Color(0xFF2C68B5),
                            title: 'Pemerintah Daerah',
                            subtitle: 'Pemantauan wilayah dan laporan, perlu login',
                            onTap: () => _open(context, const LoginScreen(role: UserRole.government)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF77838D)),
                        SizedBox(width: 5),
                        Text('Terhubung aman ke jaringan IoT FireWatch',
                            style: TextStyle(fontSize: 10, color: Color(0xFF77838D))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccessCard extends StatelessWidget {
  const _AccessCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 41,
                height: 41,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1.4)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
