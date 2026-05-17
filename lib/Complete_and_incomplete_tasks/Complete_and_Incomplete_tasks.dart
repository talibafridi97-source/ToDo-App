import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Provider import
import '../Provider/task_Provider.dart';

class CompleteAndIncompleteTasks extends StatefulWidget {
  const CompleteAndIncompleteTasks({super.key});

  @override
  State<CompleteAndIncompleteTasks> createState() => _CompleteAndIncompleteTasksState();
}

class _CompleteAndIncompleteTasksState extends State<CompleteAndIncompleteTasks> {
  @override
  Widget build(BuildContext context) {
    // ✅ Provider se data lena
    final taskProvider = Provider.of<TaskProvider>(context);
    final incompleteTasks = taskProvider.incompleteTasks;
    final completedTasks = taskProvider.completedTasks;

    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ⬅️ Header with Back Button
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context); // Wapas jane ke liye
                    },
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "Task Status",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              /// Incomplete Tasks Section
              const Text(
                "  Incomplete Tasks",
                style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 15),

              incompleteTasks.isEmpty
                  ? const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("No pending tasks!", style: TextStyle(color: Colors.white54)),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: incompleteTasks.length,
                itemBuilder: (context, index) {
                  return buildTaskTile(incompleteTasks[index], false, taskProvider);
                },
              ),

              const SizedBox(height: 30),

              /// Completed Tasks Section
              const Text(
                "  Completed Tasks",
                style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 15),

              completedTasks.isEmpty
                  ? const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("No completed tasks yet.", style: TextStyle(color: Colors.white54)),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: completedTasks.length,
                itemBuilder: (context, index) {
                  return buildTaskTile(completedTasks[index], true, taskProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTaskTile(Map<String, dynamic> task, bool isCompleted, TaskProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 5, right: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Icon(
          isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isCompleted ? Colors.green : Colors.blueAccent,
          size: 28,
        ),
        title: Text(
          task['title'],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey : Colors.black87,
          ),
        ),
        subtitle: Text(
          "${task['date']} | ${task['time']}",
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.swap_horiz, color: Colors.grey, size: 20),
        onTap: () {
          // ✅ Click karne par status switch ho jayega
          provider.toggleStatusByTitle(task['title']);
        },
      ),
    );
  }
}