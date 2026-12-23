import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';
import '../services.dart';
import '../theme.dart';
import 'log_screen.dart';
import 'reports_screen.dart';

class HomeScreen extends StatelessWidget {
  final int goal;
  final List<DrinkLog> logs;
  const HomeScreen({super.key, required this.goal, required this.logs});

  void openLog(BuildContext context, [DrinkLog? log]) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => LogScreen(goal: goal, log: log)));

  Future<void> confirmDelete(BuildContext context, DrinkLog log) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this drink?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      save(context, Db.logs.doc(log.id).delete());
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final total = totalOn(logs, now);
    final today = logs.where((l) => dayOf(l.time) == dayOf(now)).toList();
    final left = total >= goal ? 0 : goal - total;
    final progress = (total / goal).clamp(0, 1).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi there!',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        actions: [
          IconButton.filled(
            style: IconButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: navy),
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Reports',
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ReportsScreen(goal: goal, logs: logs))),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: navy, borderRadius: BorderRadius.circular(32)),
            child: Column(
              children: [
                Semantics(
                  label: '${(progress * 100).round()} percent full',
                  child: BurstDrop(progress: progress, reached: total >= goal),
                ),
                const SizedBox(height: 12),
                Text('$total / $goal ml',
                    style: text.headlineMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w900)),
                Text(
                    left == 0
                        ? 'Yay, goal reached!'
                        : '${(progress * 100).round()}% done. $left ml to go!',
                    style: text.bodyLarge?.copyWith(color: paleBlue)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: pastel, foregroundColor: navy),
            onPressed: () => openLog(context),
            icon: const Icon(Icons.add),
            label: const Text('Log water'),
          ),
          const SizedBox(height: 20),
          Text("Today's drinks",
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          if (today.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No drinks yet. Tap "Log water".')),
            ),
          for (final l in today)
            Card(
              child: ListTile(
                title: Text('${l.amount} ml ${l.drink}'),
                subtitle: Text(TimeOfDay.fromDateTime(l.time).format(context)),
                onTap: () => openLog(context, l),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: () => confirmDelete(context, l),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Water drop with a face that fills up as you drink.
class DropPainter extends CustomPainter {
  final double progress;
  DropPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final drop = Path()
      ..moveTo(75, 6)
      ..cubicTo(55, 45, 12, 75, 12, 114)
      ..arcToPoint(const Offset(138, 114),
          radius: const Radius.circular(63), clockwise: false)
      ..cubicTo(138, 75, 95, 45, 75, 6)
      ..close();
    final face = Paint()..color = navy;

    canvas.drawPath(drop, Paint()..color = Colors.white);
    canvas.save();
    canvas.clipPath(drop);
    final level = 177 - 171 * progress;
    canvas.drawRect(Rect.fromLTRB(0, level, 150, 180), Paint()..color = pastel);
    canvas.restore();

    canvas.drawCircle(const Offset(55, 112), 6, face);
    canvas.drawCircle(const Offset(95, 112), 6, face);
    canvas.drawPath(
      Path()
        ..moveTo(60, 130)
        ..quadraticBezierTo(75, 144, 90, 130),
      face
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(DropPainter old) => old.progress != progress;
}

/// Bursts the drop once, when the goal is first reached.
class BurstDrop extends StatefulWidget {
  final double progress;
  final bool reached;
  const BurstDrop({super.key, required this.progress, required this.reached});

  @override
  State<BurstDrop> createState() => _BurstDropState();
}

class _BurstDropState extends State<BurstDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4000));
    if (widget.reached) controller.value = 1; // goal dah cecah: air kekal
  }

  @override
  void didUpdateWidget(BurstDrop old) {
    super.didUpdateWidget(old);
    if (!old.reached && widget.reached) controller.forward(from: 0);
    if (old.reached && !widget.reached) controller.value = 0; // buang air
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.reached ? () => controller.forward(from: 0) : null,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          // Tunggu sikit supaya page Log water sempat tutup
          final t = ((controller.value - 0.25) / 0.75).clamp(0.0, 1.0);
          var scale = 1.0;
          if (t > 0 && t < 0.08) {
            scale = 1 + t * 3.5; // kembang
          } else if (t >= 0.08 && t < 0.3) {
            scale = 0; // pecah
          } else if (t >= 0.3 && t < 0.55) {
            scale = Curves.elasticOut.transform((t - 0.3) / 0.25); // muncul balik
          }
          return CustomPaint(
            foregroundPainter: SplashPainter(t),
            child: Transform.scale(
              scale: scale,
              child: CustomPaint(
                  size: const Size(150, 180),
                  painter: DropPainter(widget.progress)),
            ),
          );
        },
      ),
    );
  }
}

class SplashPainter extends CustomPainter {
  final double t;
  SplashPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t < 0.08) return;
    final center = size.center(Offset.zero);

    // Percikan: terpancut keluar, lepas tu jatuh
    final p = (t - 0.08) / 0.92;
    final spread = Curves.easeOut.transform((p * 2).clamp(0.0, 1.0));
    final paint = Paint()
      ..color = pastel.withValues(alpha: (1.5 - p * 1.5).clamp(0.0, 1.0));
    for (var i = 0; i < 14; i++) {
      final angle = i * pi / 7;
      final distance = 30 + spread * (i.isEven ? 100 : 65);
      canvas.drawCircle(
          center +
              Offset(cos(angle) * distance, sin(angle) * distance + 130 * p * p),
          i.isEven ? 9 : 6,
          paint);
    }

    // Air menitis dari bawah lepas titisan muncul balik
    for (var i = 0; i < 3; i++) {
      final d = (t - 0.5 - i * 0.1) / 0.28;
      if (d <= 0 || d >= 1) continue;
      canvas.drawCircle(
          Offset(center.dx + (i - 1) * 28, size.height - 8 + d * d * 50),
          7 - d * 3,
          Paint()..color = pastel.withValues(alpha: 1 - d));
    }

    // Air yang tumpah, kekal selagi goal tercapai
    final spill = ((t - 0.5) / 0.3).clamp(0.0, 1.0);
    if (spill > 0) {
      final water = Paint()..color = pastel;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(center.dx, size.height),
              width: 130 * spill,
              height: 12 * spill),
          water);
      canvas.drawCircle(Offset(4, size.height - 22), 7 * spill, water);
      canvas.drawCircle(Offset(16, size.height - 6), 4 * spill, water);
      canvas.drawCircle(
          Offset(size.width - 6, size.height - 34), 5 * spill, water);
      canvas.drawCircle(
          Offset(size.width - 12, size.height - 10), 8 * spill, water);
    }
  }

  @override
  bool shouldRepaint(SplashPainter old) => old.t != t;
}