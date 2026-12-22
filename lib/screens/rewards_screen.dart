import 'package:flutter/material.dart';
import '../models.dart';

class RewardsScreen extends StatelessWidget {
  final int goal;
  final List<DrinkLog> logs;
  const RewardsScreen({super.key, required this.goal, required this.logs});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final score = points(logs);
    List<DateTime> last(int n) => [for (var i = n - 1; i >= 0; i--) daysAgo(now, i)];
    String report(int n) {
      final days = last(n);
      final total = days.fold(0, (s, d) => s + totalOn(logs, d));
      final met = days.where((d) => reached(logs, d)).length;
      return 'Total $total ml, average ${total ~/ n} ml/day, goal met $met/$n days';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rewards & reports')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.local_fire_department, color: Colors.orange),
            title: Text('${streak(logs, now)} day streak'),
            subtitle: Text('$score reward points (10 per goal day)'),
          ),
        ),
        const Text('Last 7 days'),
        SizedBox(
          height: 150,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final d in last(7))
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    height: 120 * (totalOn(logs, d) / goal).clamp(0, 1).toDouble(),
                    color: reached(logs, d) ? Colors.green : Colors.blue,
                  ),
                  Text('${d.day}/${d.month}'),
                ]),
              ),
          ]),
        ),
        ListTile(title: const Text('Weekly report'), subtitle: Text(report(7))),
        ListTile(title: const Text('Monthly report (30 days)'), subtitle: Text(report(30))),
        const Text('Partner vouchers (demo only)'),
        for (final v in {'RM2 drink voucher': 50, 'RM5 meal voucher': 100}.entries)
          ListTile(
            leading: Icon(score >= v.value ? Icons.redeem : Icons.lock),
            title: Text(v.key),
            subtitle: Text(score >= v.value
                ? 'Unlocked'
                : '${v.value - score} more points needed'),
          ),
      ]),
    );
  }
}
