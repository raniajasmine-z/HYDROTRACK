import 'package:flutter/material.dart';
import '../models.dart';

class HistoryScreen extends StatelessWidget {
  final int goal;
  final List<DrinkLog> logs;
  const HistoryScreen({super.key, required this.goal, required this.logs});

  @override
  Widget build(BuildContext context) {
    final days = logs.map((l) => dayOf(l.time)).toSet().toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Intake history')),
      body: days.isEmpty
          ? const Center(child: Text('No history yet.'))
          : ListView(children: [
        for (final d in days)
          ListTile(
            leading: Icon(
              reached(logs, d) ? Icons.check_circle : Icons.cancel,
              color: reached(logs, d) ? Colors.green : Colors.grey,
            ),
            title: Text('${d.day}/${d.month}/${d.year}'),
            subtitle:
            Text(reached(logs, d) ? 'Target reached' : 'Not reached'),
            trailing: Text('${totalOn(logs, d)} ml'),
          ),
      ]),
    );
  }
}
