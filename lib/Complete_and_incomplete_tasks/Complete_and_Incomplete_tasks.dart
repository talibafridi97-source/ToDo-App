import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Manage_Time/Manage_Your_Time.dart';
import '../Provider/task_Provider.dart';
import '../Setting_Screen/Setting_Screen.dart';
import '../Task_List_Screen/Tast_List_Screen.dart';

class CompleteAndIncompleteTasks extends StatefulWidget {
  const CompleteAndIncompleteTasks({super.key});

  @override
  State<CompleteAndIncompleteTasks> createState() => _CompleteAndIncompleteTasksState();
}

class _CompleteAndIncompleteTasksState extends State<CompleteAndIncompleteTasks> {
  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final incompleteTasks = taskProvider.incompleteTasks;
    final completedTasks = taskProvider.completedTasks;

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0D47A1),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TaskListScreen()));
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
      backgroundColor: const Color(0xFF0D47A1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22)),
                  const SizedBox(width: 10),
                  const Text("Task Status", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 25),
              _buildSectionTitle("Incomplete Tasks"),
              incompleteTasks.isEmpty ? _emptyMsg() : _buildList(incompleteTasks, taskProvider),
              const SizedBox(height: 30),
              _buildSectionTitle("Completed Tasks"),
              completedTasks.isEmpty ? _emptyMsg() : _buildList(completedTasks, taskProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text("  $title", style: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500));
  }

  Widget _emptyMsg() {
    return const Padding(padding: EdgeInsets.all(20.0), child: Text("No tasks here!", style: TextStyle(color: Colors.white54)));
  }

  Widget _buildList(List<Map<String, dynamic>> tasks, TaskProvider provider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        bool isDone = task['isDone'] ?? false;
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            leading: IconButton(
              icon: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.green : Colors.blue),
              onPressed: () => provider.toggleStatusByTitle(task['id'], isDone),
            ),
            title: Text(task['title'], style: TextStyle(fontWeight: FontWeight.bold, decoration: isDone ? TextDecoration.lineThrough : null)),
            subtitle: Text("${task['date']} | ${task['time']}"),
          ),
        );
      },
    );
  }
}
