import 'package:flutter/material.dart';
import '../models.dart';
import 'app_shell.dart';

/// Dipertahankan agar login_screen dan citizen_data_screen tidak perlu diubah.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.role, this.userName});
  final UserRole role;
  final String? userName;

  @override
  Widget build(BuildContext context) => AppShell(role: role, userName: userName);
}
