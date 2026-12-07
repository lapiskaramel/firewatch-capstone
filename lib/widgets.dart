import 'package:flutter/material.dart';
import 'theme.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double box = compact ? 52 : 66;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: box,
          height: box,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(compact ? 16 : 20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFED3B25), Color(0xFFBE1F16)],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x45DC3324), blurRadius: 25, offset: Offset(0, 12)),
            ],
          ),
          child: Icon(Icons.local_fire_department_outlined,
              color: Colors.white, size: compact ? 28 : 34),
        ),
        SizedBox(height: compact ? 10 : 15),
        const Text(
          'SISTEM PERINGATAN DINI',
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 4),
        Text.rich(
          const TextSpan(children: [
            TextSpan(text: 'Fire'),
            TextSpan(text: 'Watch', style: TextStyle(color: AppColors.red)),
          ]),
          style: TextStyle(
            fontSize: compact ? 24 : 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pantau. Cegah. Lindungi.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x1234414C), blurRadius: 35, offset: Offset(0, 12)),
        ],
      ),
      child: child,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = 'gray'});
  final String label;
  final String tone;

  static const Map<String, List<Color>> _tones = {
    'red': [Color(0xFFFFEBE9), Color(0xFFC8271D)],
    'yellow': [Color(0xFFFFF3CE), Color(0xFF8B6500)],
    'green': [Color(0xFFE6F5ED), Color(0xFF18774F)],
    'blue': [Color(0xFFE6F1FF), Color(0xFF2468B8)],
    'orange': [Color(0xFFFFF0E6), Color(0xFFC6531E)],
    'gray': [Color(0xFFEEF1F3), Color(0xFF64717D)],
  };

  @override
  Widget build(BuildContext context) {
    final colors = _tones[tone] ?? _tones['gray']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors[0],
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: colors[1],
        ),
      ),
    );
  }
}

InputDecoration fieldDecoration(String hint, {IconData? icon, Widget? suffix}) {
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: c),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFA4ADB5)),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 18, color: const Color(0xFF84909A)),
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFFBFCFC),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: border(const Color(0xFFDCE1E5)),
    enabledBorder: border(const Color(0xFFDCE1E5)),
    focusedBorder: border(AppColors.red),
    errorBorder: border(AppColors.red),
    focusedErrorBorder: border(AppColors.red),
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, required this.field});
  final String label;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ),
        field,
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }
}

class BackLink extends StatelessWidget {
  const BackLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(),
        child: const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chevron_left, size: 18, color: AppColors.muted),
              Text('Kembali',
                  style: TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
