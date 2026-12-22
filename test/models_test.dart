import 'package:flutter_test/flutter_test.dart';
import 'package:hydrotrack/models.dart';

void main() {
  final now = DateTime(2026, 12, 16, 12);
  DrinkLog log(int amount, int ago) =>
      DrinkLog('x', 'Water', amount, 2000, daysAgo(now, ago));

  test('recommended goal', () => expect(recommendedGoal(60, 'Moderate'), 2450));
  test('total per day', () => expect(totalOn([log(250, 0), log(500, 0)], now), 750));
  test('streak keeps going while today is unfinished', () {
    expect(streak([log(100, 0), log(2000, 1), log(2000, 2)], now), 2);
  });
  test('points', () => expect(points([log(2000, 0), log(2000, 1)]), 20));
}
