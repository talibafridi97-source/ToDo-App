import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Provider import
import '../Complete_and_incomplete_tasks/Complete_and_Incomplete_tasks.dart';
import '../Provider/task_Provider.dart';
import '../Add_Task_Page/Add_task_page.dart';
import '../Setting_Screen/Setting_Screen.dart';
import '../Task_Details_Screen/Tasks_Details_Screen.dart';

class TastListScreen extends StatefulWidget {
  const TastListScreen({super.key});

  @override
  State<TastListScreen> createState() => _TastListScreenState();
}

class _TastListScreenState extends State<TastListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Addtaskpage()),
          );
        },
        backgroundColor: const Color(0xFF81D4FA),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 35),
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          // Yahan hover color set hoga jo icons ke peeche dikhega
          hoverColor: Colors.white12,
        ),
        child: BottomNavigationBar(
          mouseCursor: SystemMouseCursors.click, // Mouse pointer ko 'Hand' banane ke liye
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF0D47A1),
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white54,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          currentIndex: 1, // Current page ka index
          onTap: (index) {
            if (index == 0) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CompleteAndIncompleteTasks()));
            } else if (index == 3) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            }
            // Note: index 1 par navigation nahi dali kyunki hum usi page par hain
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: ""),
            BottomNavigationBarItem(icon: Icon(Icons.format_list_bulleted), label: ""),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: ""),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: ""),
          ],
        ),
      ),



      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar aur Sort Row (Waisa hi rahega)
              const SizedBox(height: 30),
              const Text("  Tasks Lists", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),

              // ✅ CONSUMER: Ye data khud update karega
              Consumer<TaskProvider>(
                builder: (context, taskProvider, child) {
                  final tasks = taskProvider.allTasks;

                  return tasks.isEmpty
                      ? const Center(child: Text("No tasks added yet!", style: TextStyle(color: Colors.white70)))
                      : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(task['title'] ?? "Untitled", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                    Text("${task['date']} | ${task['time']}", style: const TextStyle(color: Colors.black54, fontSize: 13)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () {
                                  // Hum title ke zariye delete kar rahe hain
                                  String taskTitle = taskProvider.allTasks[index]['title'];
                                  taskProvider.deleteTaskByTitle(taskTitle);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, color: Colors.indigo, size: 18),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => TasksDetailsScreen(taskData: task)),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}