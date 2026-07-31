import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toodoo_app/Manage_Time/Manage_Your_Time.dart';
import 'package:toodoo_app/Task_List_Screen/Tast_List_Screen.dart';
import '../Add_Task_Page/Add_task_page.dart';
import '../Complete_and_incomplete_tasks/Complete_and_Incomplete_tasks.dart';
import '../Provider/task_Provider.dart';
import '../Setting_Screen/Setting_Screen.dart';

class TasksDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  const TasksDetailsScreen({super.key, required this.taskData});

  @override
  State<TasksDetailsScreen> createState() => _TasksDetailsScreenState();
}

class _TasksDetailsScreenState extends State<TasksDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0D47A1),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const CompleteAndIncompleteTasks()));
          else if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TaskListScreen()));
          else if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageYourTime()));
          else if (index == 3) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.format_list_bulleted), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: ""),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A237E), Color(0xFF0D47A1)])),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Consumer<TaskProvider>(
              builder: (context, provider, child) {
                // Latest data provider se le rahe hain
                final task = provider.allTasks.firstWhere((t) => t['id'] == widget.taskData['id'], orElse: () => widget.taskData);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_ios_new, color: Colors.blueAccent, size: 22)),
                        const SizedBox(width: 15),
                        const Text("Task Details", style: TextStyle(fontSize: 20, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(task['title'] ?? "", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
                        IconButton(
                          icon: const Icon(Icons.edit_note, color: Colors.white70, size: 30),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => Addtaskpage(isEditMode: true, taskData: task),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text("${task['date']} | ${task['time']}", style: const TextStyle(color: Colors.white60, fontSize: 16)),
                    const SizedBox(height: 30),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 20),
                    Text(task['description'] ?? "No description", style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5)),
                    const Spacer(),
                    Row(
                      children: [
                        _actionBtn(Icons.check_circle, "Done", Colors.tealAccent, () {
                          provider.toggleStatusByTitle(task['id'], task['isDone'] ?? false);
                          Navigator.pop(context);
                        }),
                        _actionBtn(Icons.delete, "Delete", Colors.redAccent, () {
                          provider.deleteTaskById(task['id']);
                          Navigator.pop(context);
                        }),
                        _actionBtn(
                          (task['isPinned'] ?? false) ? Icons.push_pin : Icons.push_pin_outlined,
                          "Pin",
                          (task['isPinned'] ?? false) ? Colors.amber : Colors.white60,
                          () => provider.togglePinStatus(task['id'], task['isPinned'] ?? false)
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(15)),
          child: Column(children: [Icon(icon, color: color), const SizedBox(height: 5), Text(label, style: const TextStyle(color: Colors.white, fontSize: 12))]),
        ),
      ),
    );
  }
}
