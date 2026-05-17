import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Step 1: Import provider package
import 'Add_Task_Page/Add_task_page.dart';
import 'Complete_and_incomplete_tasks/Complete_and_Incomplete_tasks.dart';
import 'Provider/task_Provider.dart';
import 'Setting_Screen/Setting_Screen.dart';
import 'Splash_Screen/Splash_Screen.dart';
import 'Task_Details_Screen/Tasks_Details_Screen.dart';
import 'Task_List_Screen/Tast_List_Screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => TaskProvider(),
      child: const MyApp(),
    ),
  );
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false,
      home: TastListScreen(),);
  }
}
