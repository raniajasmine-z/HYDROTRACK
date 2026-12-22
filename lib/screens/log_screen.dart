import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models.dart';
import '../services.dart';

class LogScreen extends StatefulWidget {
  final int goal;
  final DrinkLog? log;
  const LogScreen({super.key, required this.goal, this.log});
  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final form = GlobalKey<FormState>();
  late final amount =
  TextEditingController(text: '${widget.log?.amount ?? 250}');
  late String drink = widget.log?.drink ?? 'Water';

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    final data = {'amount': int.parse(amount.text), 'drink': drink};
    final log = widget.log;
    save(
      context,
      log == null
          ? Db.logs.add({
        ...data,
        'goal': widget.goal,
        'time': Timestamp.now(),
      })
          : Db.logs.doc(log.id).update(data),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(title: Text(widget.log == null ? 'Log water' : 'Edit drink')),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(spacing: 8, children: [
              for (final ml in [150, 250, 500, 750])
                ActionChip(
                    label: Text('$ml ml'),
                    onPressed: () => amount.text = '$ml'),
            ]),
            TextFormField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (ml)'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n != null && n > 0 && n <= 2000 ? null : 'Enter 1 to 2000';
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: drink,
              items: [
                for (final d in ['Water', 'Tea', 'Coffee', 'Juice'])
                  DropdownMenuItem(value: d, child: Text(d)),
              ],
              onChanged: (v) => drink = v!,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: submit, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
