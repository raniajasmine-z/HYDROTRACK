import 'package:cloud_firestore/cloud_firestore.dart';

class DrinkLog {
  final String id, drink;
  final int amount, goal;
  final DateTime time;
  DrinkLog(this.id, this.drink, this.amount, this.goal, this.time);

  static DrinkLog fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
      DrinkLog(d.id, d['drink'], d['amount'], d['goal'],
          (d['time'] as Timestamp).toDate());
}

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

// Calendar arithmetic, safe across clock changes
DateTime daysAgo(DateTime t, int n) => DateTime(t.year, t.month, t.day - n);

int totalOn(List<DrinkLog> logs, DateTime day) => logs
    .where((l) => dayOf(l.time) == dayOf(day))
    .fold(0, (sum, l) => sum + l.amount);

// Logs are newest first, so the first match holds that day's latest goal
bool reached(List<DrinkLog> logs, DateTime day) {
  final onDay = logs.where((l) => dayOf(l.time) == dayOf(day));
  return onDay.isNotEmpty && totalOn(logs, day) >= onDay.first.goal;
}

// An unfinished today does not break the streak
int streak(List<DrinkLog> logs, DateTime now) {
  final start = reached(logs, now) ? 0 : 1;
  var count = 0;
  while (reached(logs, daysAgo(now, start + count))) {
    count++;
  }
  return count;
}

int points(List<DrinkLog> logs) =>
    logs.map((l) => dayOf(l.time)).toSet().where((d) => reached(logs, d)).length * 10;

// General self-tracking estimate: 35 ml per kg plus an activity bonus
int recommendedGoal(double weightKg, String activity) {
  final extra = {'Low': 0, 'Moderate': 350, 'High': 700}[activity] ?? 0;
  return (weightKg * 35 + extra).round();
}
