import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toodoo_app/Manage_Time/Manage_Your_Time.dart';
import '../Complete_and_incomplete_tasks/Complete_and_Incomplete_tasks.dart';
import '../Provider/task_Provider.dart';
import '../Add_Task_Page/Add_task_page.dart';
import '../Setting_Screen/Setting_Screen.dart';
import '../Task_Details_Screen/Tasks_Details_Screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool? _isAscending;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F4C81),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const Addtaskpage())),
        backgroundColor: const Color(0xFF81D4FA),
        child: const Icon(Icons.add, color: Colors.white, size: 35),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0D47A1),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const CompleteAndIncompleteTasks()));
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
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: const Color(0xFF1A365D).withOpacity(0.4), borderRadius: BorderRadius.circular(10)),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(hintText: 'Search tasks...', hintStyle: TextStyle(color: Colors.white54), border: InputBorder.none, suffixIcon: Icon(Icons.search, color: Colors.white54)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(color: const Color(0xFF1A365D).withOpacity(0.4), borderRadius: BorderRadius.circular(10)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<bool?>(
                          value: _isAscending,
                          dropdownColor: const Color(0xFF0D47A1),
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          hint: const Text("Sort", style: TextStyle(color: Colors.white54)),
                          items: const [
                            DropdownMenuItem(value: null, child: Text("Default")),
                            DropdownMenuItem(value: true, child: Text("A-Z")),
                            DropdownMenuItem(value: false, child: Text("Z-A")),
                          ],
                          onChanged: (v) => setState(() => _isAscending = v),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer<TaskProvider>(
                builder: (context, provider, child) {
                  List<dynamic> tasks = List.from(provider.allTasks);

                  // 🔎 Search Logic
                  if (_searchQuery.isNotEmpty) {
                    tasks = tasks.where((t) => t['title'].toString().toLowerCase().contains(_searchQuery)).toList();
                  }

                  // 📊 Sort Logic
                  if (_isAscending != null) {
                    tasks.sort((a, b) {
                      String titleA = (a['title'] ?? "").toString().toLowerCase();
                      String titleB = (b['title'] ?? "").toString().toLowerCase();
                      return _isAscending! ? titleA.compareTo(titleB) : titleB.compareTo(titleA);
                    });
                  }

                  if (tasks.isEmpty) return const Center(child: Text("No tasks found!", style: TextStyle(color: Colors.white70)));

                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: task['isDone'] == true ? Colors.green : Colors.blue.shade100,
                            child: Icon(
                              task['isDone'] == true ? Icons.check : Icons.notifications_active_outlined,
                              color: task['isDone'] == true ? Colors.white : Colors.blue,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            task['title'] ?? "", 
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: task['isDone'] == true ? TextDecoration.lineThrough : null,
                            )
                          ),
                          subtitle: Text("${task['date']} | ${task['time']}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red), 
                                onPressed: () => provider.deleteTaskById(task['id'])
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16),
                            ],
                          ),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TasksDetailsScreen(taskData: task))),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
