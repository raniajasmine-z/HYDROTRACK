import 'package:flutter/material.dart';
import '../models.dart';

class ReportsScreen extends StatelessWidget {
  final int goal;
  final List<DrinkLog> logs;
  const ReportsScreen({super.key, required this.goal, required this.logs});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    Widget summary(String title, int n) {
      final days = [for (var i = 0; i < n; i++) daysAgo(now, i)];
      final total = days.fold(0, (s, d) => s + totalOn(logs, d));
      final met = days.where((d) => reached(logs, d)).length;
      return Card(
        child: ListTile(
          title: Text(title),
          subtitle: Text('Total: $total ml\n'
              'Average: ${total ~/ n} ml/day\n'
              'Goal met: $met/$n days'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          summary('Weekly report', 7),
          summary('Monthly report (30 days)', 30),
        ],
      ),
    );
  }
}
