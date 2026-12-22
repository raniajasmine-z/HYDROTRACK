import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models.dart';
import '../services.dart';

class GoalScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  const GoalScreen({super.key, required this.profile});
  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  late final goal =
  TextEditingController(text: '${widget.profile['goal'] ?? 2000}');
  final weight = TextEditingController();
  String activity = 'Low';
  late int minutes = widget.profile['reminder'] ?? 0;

  @override
  void dispose() {
    goal.dispose();
    weight.dispose();
    super.dispose();
  }

  void set(Map<String, Object> data) =>
      save(context, Db.user.set(data, SetOptions(merge: true)));

  void saveGoal() {
    final n = int.tryParse(goal.text);
    if (n == null || n < 500 || n > 6000) {
      return snack(context, 'Goal must be 500 to 6000 ml');
    }
    set({'goal': n});
    snack(context, 'Goal saved');
  }

  void recommend() {
    final kg = double.tryParse(weight.text);
    if (kg == null || kg < 20 || kg > 200) {
      return snack(context, 'Enter a weight from 20 to 200 kg');
    }
    goal.text = '${recommendedGoal(kg, activity).clamp(500, 6000)}';
    snack(context, 'Suggestion filled in. Tap Save goal.');
  }

  Future<void> remind(int value) async {
    if (value > 0 && !await Reminders.allowed()) {
      if (mounted) snack(context, 'Allow notifications in phone settings');
      return;
    }
    await Reminders.schedule(value);
    if (!mounted) return;
    setState(() => minutes = value);
    set({'reminder': value});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goal & reminders')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          controller: goal,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Daily goal (ml)'),
        ),
        FilledButton(onPressed: saveGoal, child: const Text('Save goal')),
        const Divider(height: 32),
        TextField(
          controller: weight,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Body weight (kg)'),
        ),
        DropdownButtonFormField<String>(
          initialValue: activity,
          decoration: const InputDecoration(labelText: 'Activity level'),
          items: [
            for (final a in ['Low', 'Moderate', 'High'])
              DropdownMenuItem(value: a, child: Text(a)),
          ],
          onChanged: (v) => activity = v!,
        ),
        OutlinedButton(onPressed: recommend, child: const Text('Recommend a goal')),
        const Text('General self-tracking estimate, not medical advice.'),
        const Divider(height: 32),
        const Text('Remind me'),
        Wrap(spacing: 8, children: [
          for (final m in [0, 30, 60, 120])
            ChoiceChip(
              label: Text(m == 0 ? 'Off' : 'Every $m min'),
              selected: minutes == m,
              onSelected: (_) => remind(m),
            ),
        ]),
        TextButton(
          onPressed: () async {
            if (await Reminders.allowed()) await Reminders.test();
          },
          child: const Text('Send test notification'),
        ),
        OutlinedButton(
          onPressed: () async {
            await Reminders.schedule(0);
            await FirebaseAuth.instance.signOut();
          },
          child: const Text('Log out'),
        ),
      ]),
    );
  }
}
