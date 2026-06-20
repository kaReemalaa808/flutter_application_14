
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'taskaty_home.dart';

void main() async {
  await Hive.initFlutter('./hive');
  await Hive.openBox('taskBox');
  await Hive.openBox('doneBox');
  await Hive.openBox('userBox');
  runApp(const Taskaty());
}

class Taskaty extends StatelessWidget {
  const Taskaty({super.key});

  // This widget is the root of youger application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const TaskatyHome(),
    );
  }
}
