import 'package:flutter/material.dart';
import '../models.dart';
import '../services.dart';
import 'log_screen.dart';

class HomeScreen extends StatelessWidget {
  final int goal;
  final List<DrinkLog> logs;
  const HomeScreen({super.key, required this.goal, required this.logs});

  void open(BuildContext context, [DrinkLog? log]) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => LogScreen(goal: goal, log: log)));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final total = totalOn(logs, now);
    final today = logs.where((l) => dayOf(l.time) == dayOf(now));
    final left = total >= goal ? 0 : goal - total;

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => open(context),
        icon: const Icon(Icons.add),
        label: const Text('Log water'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Center(
            child: SizedBox.square(
              dimension: 180,
              child: CircularProgressIndicator(
                value: (total / goal).clamp(0, 1).toDouble(),
                strokeWidth: 16,
                backgroundColor: Colors.blue.shade50,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('$total / $goal ml (${(total * 100 / goal).round()}%)\n$left ml left',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 16),
          if (today.isEmpty)
            const Center(child: Text('No drinks yet. Tap "Log water".')),
          for (final l in today)
            ListTile(
              leading: const Icon(Icons.local_drink),
              title: Text('${l.amount} ml ${l.drink}'),
              subtitle: Text(TimeOfDay.fromDateTime(l.time).format(context)),
              onTap: () => open(context, l),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Delete this drink?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(c),
                            child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (yes == true && context.mounted) {
                    save(context, Db.logs.doc(l.id).delete());
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
