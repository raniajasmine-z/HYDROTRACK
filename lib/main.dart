import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'models.dart';
import 'services.dart';
import 'screens/auth_screen.dart';
import 'screens/goal_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/rewards_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Reminders.init();
  runApp(MaterialApp(
    title: 'HydroTrack',
    theme: appTheme(),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, s) => s.data == null
          ? const AuthScreen()
          : Shell(key: ValueKey(s.data!.uid)),
    ),
  ));
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final profile = Db.user.snapshots();
  final logs = Db.logs.orderBy('time', descending: true).snapshots();
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: profile,
      builder: (_, p) => StreamBuilder(
        stream: logs,
        builder: (_, l) {
          if (p.hasError || l.hasError) {
            return Scaffold(body: Center(child: Text('${p.error ?? l.error}')));
          }
          if (!p.hasData || !l.hasData) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final data = p.data!.data() ?? {};
          final goal = (data['goal'] ?? 2000) as int;
          final list = l.data!.docs.map(DrinkLog.fromDoc).toList();
          return Scaffold(
            body: [
              HomeScreen(goal: goal, logs: list),
              HistoryScreen(goal: goal, logs: list),
              // Ganti dengan LocationPage bila Shy siap
              const Scaffold(body: Center(child: Text('Map coming soon'))),
              RewardsScreen(goal: goal, logs: list),
              GoalScreen(profile: data),
            ][tab],
            bottomNavigationBar: NavigationBar(
              selectedIndex: tab,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
              onDestinationSelected: (i) => setState(() => tab = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.access_time), label: 'History'),
                NavigationDestination(icon: Icon(Icons.pin_drop_outlined), label: 'Map'),
                NavigationDestination(icon: Icon(Icons.card_giftcard), label: 'Rewards'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
            ),
          );
        },
      ),
    );
  }
}
