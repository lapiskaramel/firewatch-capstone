import 'package:flutter/material.dart';
import 'theme.dart';

const _tones = {
  'red': [Color(0xFFC8271D), Color(0xFFFFEBE9)],
  'yellow': [Color(0xFF8B6500), Color(0xFFFFF3CE)],
  'green': [Color(0xFF18774F), Color(0xFFE6F5ED)],
  'blue': [Color(0xFF2468B8), Color(0xFFE6F1FF)],
  'orange': [Color(0xFFC6531E), Color(0xFFFFF0E6)],
  'gray': [Color(0xFF64717D), Color(0xFFEEF1F3)],
};

class FwBadge extends StatelessWidget {
  const FwBadge(this.text, {super.key, this.tone = 'gray'});
  final String text;
  final String tone;
  @override
  Widget build(BuildContext context) {
    final t = _tones[tone]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: t[1], borderRadius: BorderRadius.circular(99)),
      child: Text(text.toUpperCase(), style: TextStyle(color: t[0], fontSize: 9, fontWeight: FontWeight.w800)),
    );
  }
}

class FwCard extends StatelessWidget {
  const FwCard({
    super.key,
    required this.child,
    this.onTap,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.only(bottom: 10),
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final EdgeInsets padding, margin;
  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Material(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class FwTile extends StatelessWidget {
  const FwTile({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    this.trailing,
    this.onTap,
    this.color = AppColors.red,
    this.bg = const Color(0xFFFFEBE9),
  });
  final IconData icon;
  final String title;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color color, bg;
  @override
  Widget build(BuildContext context) => FwCard(
        onTap: onTap,
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              if (sub != null) ...[
                const SizedBox(height: 3),
                Text(sub!, style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4)),
              ],
            ]),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ]),
      );
}

class FwHeading extends StatelessWidget {
  const FwHeading(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ?trailing,
        ]),
      );
}

class FwPage extends StatelessWidget {
  const FwPage({super.key, required this.title, this.subtitle, required this.children, this.actions});
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          actions: actions,
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom), children: children),
          ),
        ),
      );
}

class FwButton extends StatelessWidget {
  const FwButton(this.label, {super.key, this.icon, this.onPressed, this.outline = false});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool outline;
  @override
  Widget build(BuildContext context) {
    final child = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    ]);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: outline
          ? OutlinedButton(onPressed: onPressed, style: OutlinedButton.styleFrom(shape: shape, foregroundColor: AppColors.ink), child: child)
          : FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(shape: shape, backgroundColor: AppColors.red), child: child),
    );
  }
}

// ───────────── Peta ilustrasi (placeholder sebelum pakai peta sungguhan) ─────────────
class FwMapCard extends StatelessWidget {
  const FwMapCard({super.key, this.height = 190, this.legend = true});
  final double height;
  final bool legend;

  Widget _marker(Color c, IconData i, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Color(0x5518251F), blurRadius: 7, offset: Offset(0, 2))],
        ),
        child: Icon(i, color: Colors.white, size: size * .5),
      );

  Widget _dot(Color c, String t) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(t, style: const TextStyle(fontSize: 9)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFE8EEE5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE3DB)),
        ),
        child: LayoutBuilder(builder: (_, c) {
          final w = c.maxWidth, h = c.maxHeight;
          return Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter())),
            const Positioned(left: 15, top: 14, child: Text('Bukit Barisan', style: TextStyle(fontSize: 9, color: Color(0xFF849087), fontWeight: FontWeight.w600))),
            const Positioned(right: 20, bottom: 18, child: Text('Sukadana', style: TextStyle(fontSize: 9, color: Color(0xFF849087), fontWeight: FontWeight.w600))),
            Positioned(left: w * .14, top: h * .50, child: _marker(AppColors.green, Icons.memory, 30)),
            Positioned(left: w * .84 - 15, top: h * .18, child: _marker(AppColors.yellow, Icons.memory, 30)),
            Positioned(left: w * .46, top: h * .34, child: _marker(AppColors.red, Icons.local_fire_department, 36)),
            if (legend)
              Positioned(
                left: 10,
                bottom: 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xEBFFFFFF), borderRadius: BorderRadius.circular(9)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    _dot(AppColors.green, 'Aman'),
                    _dot(AppColors.yellow, 'Waspada'),
                    _dot(AppColors.red, 'Bahaya'),
                  ]),
                ),
              ),
          ]);
        }),
      );
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final river = Paint()
      ..color = const Color(0xFFB7DBE5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(s.width * .45, s.height * .85)
        ..quadraticBezierTo(s.width * .65, s.height * .35, s.width * 1.0, s.height * .12),
      river,
    );
    final edge = Paint()
      ..color = const Color(0xFFD8DED7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15;
    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    void line(double x1, double y1, double x2, double y2) {
      final a = Offset(s.width * x1, s.height * y1), b = Offset(s.width * x2, s.height * y2);
      canvas.drawLine(a, b, edge);
      canvas.drawLine(a, b, road);
    }
    line(0, .62, 1, .38);
    line(.1, 0, .45, 1);
    line(0, .85, 1, .8);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
