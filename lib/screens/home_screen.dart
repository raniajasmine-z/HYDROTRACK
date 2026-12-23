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
                  child: CustomPaint(
                      size: const Size(150, 180),
                      painter: DropPainter(progress)),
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
