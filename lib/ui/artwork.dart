import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';

IconData motifIcon(String motif) => switch (motif) {
      'ledger' => Icons.receipt_long,
      'hammer' => Icons.handyman,
      'home' => Icons.home_work,
      _ => Icons.handyman,
    };

/// Rich colours for rooms and categories: every block gets its own.
const List<Color> blockColors = [
  Color(0xFF0E7C7B),
  Color(0xFFF2A03D),
  Color(0xFFD94F30),
  Color(0xFF3E6FB0),
  Color(0xFF8A4B7A),
  Color(0xFF5B8C3E),
  Color(0xFFC0872B),
  Color(0xFF2F4858),
];

Color blockColor(int index) => blockColors[index.abs() % blockColors.length];

Color colorForName(String name) =>
    blockColor(name.codeUnits.fold<int>(0, (a, b) => a + b));

IconData roomIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('kitchen') || name.contains('مطبخ')) return Icons.kitchen;
  if (n.contains('bath') || name.contains('حمام')) return Icons.bathtub;
  if (n.contains('bed') || name.contains('نوم')) return Icons.bed;
  if (n.contains('living') || name.contains('معيشة') || name.contains('صالون')) {
    return Icons.weekend;
  }
  if (n.contains('hall') || name.contains('مدخل')) return Icons.door_front_door;
  if (n.contains('garden') || name.contains('حديقة')) return Icons.yard;
  if (n.contains('roof') || name.contains('سطح')) return Icons.roofing;
  return Icons.meeting_room;
}

IconData kindIcon(String kind) => switch (kind) {
      'payment' => Icons.payments,
      'expense' => Icons.receipt_long,
      'quote' => Icons.request_quote,
      'change' => Icons.change_circle,
      'material' => Icons.inventory_2,
      'task' => Icons.task_alt,
      _ => Icons.circle,
    };

/// A house under renovation, drawn by code: roof, scaffold, paint roller,
/// toolbox and sun. It bobs gently and stops in the background, so the
/// first screen feels alive without costing frames.
class HeroArt extends StatefulWidget {
  const HeroArt({
    super.key,
    required this.motif,
    this.height = 190,
    this.caption,
  });

  final String motif;
  final double height;
  final String? caption;

  @override
  State<HeroArt> createState() => _HeroArtState();
}

class _HeroArtState extends State<HeroArt> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spec = AppScope.of(context).spec;
    final p = Palette.of(spec, theme.brightness);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF0E7C7B),
                    const Color(0xFF2F4858),
                    p.accent.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _HousePainter(phase: _controller.value),
              ),
            ),
            if (widget.caption != null)
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 12,
                child: Text(
                  widget.caption!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HousePainter extends CustomPainter {
  _HousePainter({required this.phase});
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final bob = math.sin(phase * math.pi * 2) * 3;
    final w = size.width;
    final h = size.height;
    Paint fill(Color c) => Paint()..color = c;
    // Sun and clouds.
    canvas.drawCircle(
        Offset(w * 0.86, h * 0.22 + bob), 20, fill(const Color(0xFFF6C453)));
    canvas.drawCircle(Offset(w * 0.16, h * 0.2), 14,
        fill(Colors.white.withValues(alpha: 0.75)));
    canvas.drawCircle(Offset(w * 0.24, h * 0.17), 18,
        fill(Colors.white.withValues(alpha: 0.75)));
    canvas.drawCircle(Offset(w * 0.66, h * 0.14), 12,
        fill(Colors.white.withValues(alpha: 0.55)));
    // Ground.
    canvas.drawRect(Rect.fromLTWH(0, h * 0.86, w, h * 0.14),
        fill(const Color(0xFF5B8C3E).withValues(alpha: 0.9)));
    // House body.
    final house = Rect.fromLTWH(w * 0.3, h * 0.42, w * 0.4, h * 0.44);
    canvas.drawRRect(
        RRect.fromRectAndRadius(house, const Radius.circular(6)),
        fill(const Color(0xFFFFF3E0)));
    // Fresh paint half.
    canvas.drawRect(
        Rect.fromLTWH(house.left, house.top, house.width / 2, house.height),
        fill(const Color(0xFFF2A03D).withValues(alpha: 0.75)));
    // Roof.
    final roof = Path()
      ..moveTo(w * 0.26, h * 0.44)
      ..lineTo(w * 0.5, h * 0.18 + bob * 0.4)
      ..lineTo(w * 0.74, h * 0.44)
      ..close();
    canvas.drawPath(roof, fill(const Color(0xFFD94F30)));
    // Door and windows.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.465, h * 0.62, w * 0.07, h * 0.24),
            const Radius.circular(4)),
        fill(const Color(0xFF2F4858)));
    for (final x in [0.35, 0.6]) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * x, h * 0.52, w * 0.07, h * 0.13),
              const Radius.circular(4)),
          fill(const Color(0xFFBFE3EA)));
    }
    // Scaffold poles.
    final pole = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(w * 0.76, h * 0.86), Offset(w * 0.76, h * 0.3), pole);
    canvas.drawLine(Offset(w * 0.84, h * 0.86), Offset(w * 0.84, h * 0.3), pole);
    canvas.drawLine(Offset(w * 0.74, h * 0.45), Offset(w * 0.86, h * 0.45), pole);
    canvas.drawLine(Offset(w * 0.74, h * 0.65), Offset(w * 0.86, h * 0.65), pole);
    // Paint roller.
    final rollerY = h * 0.5 + bob;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.18, rollerY, w * 0.09, h * 0.07),
            const Radius.circular(5)),
        fill(const Color(0xFF3E6FB0)));
    canvas.drawLine(Offset(w * 0.225, rollerY + h * 0.07),
        Offset(w * 0.225, rollerY + h * 0.2), pole);
    // Toolbox.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.76, w * 0.13, h * 0.1),
            const Radius.circular(5)),
        fill(const Color(0xFFD94F30)));
    canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.72, w * 0.05, h * 0.04),
        fill(const Color(0xFF8A4B7A)));
    // Sparkles.
    final dot = fill(Colors.white.withValues(alpha: 0.8));
    for (var i = 0; i < 6; i++) {
      final x = w * (0.1 + i * 0.15);
      final y = h * (0.12 + (i % 3) * 0.08) + bob * (i.isEven ? 1 : -1);
      canvas.drawCircle(Offset(x, y), 2.4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _HousePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// An animated progress ring with a big number in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.fraction,
    required this.centerText,
    required this.label,
    this.color = const Color(0xFF0E7C7B),
    this.size = 132,
  });

  final double fraction;
  final String centerText;
  final String label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: clamped),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => CustomPaint(
              painter: _RingPainter(fraction: value, color: color),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(centerText,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium),
      ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.fraction, required this.color});
  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.16);
    canvas.drawCircle(center, radius, track);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2, math.pi * 2 * fraction, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.color != color;
}

/// Simple animated bars for reports: label, value text, coloured bar.
class BarRows extends StatelessWidget {
  const BarRows({super.key, required this.rows});
  final List<({String label, num value, String valueText})> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (rows.isEmpty) return const SizedBox.shrink();
    final maxValue = rows.map((r) => r.value.abs()).reduce(math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          Row(
            children: [
              Expanded(
                child: Text(rows[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall),
              ),
              Text(rows[i].valueText,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(
                begin: 0,
                end: maxValue == 0 ? 0 : rows[i].value.abs() / maxValue),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: 14,
                backgroundColor: blockColor(i).withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(blockColor(i)),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
