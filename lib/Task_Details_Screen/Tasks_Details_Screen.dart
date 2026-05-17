import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Step 1: Provider import karein
import '../Complete_and_incomplete_tasks/Complete_and_Incomplete_tasks.dart';
import '../Provider/task_Provider.dart'; // ✅ Step 2: Apna provider file import karein

class TasksDetailsScreen extends StatefulWidget {
  // 1. Constructor mein data mangwa rahe hain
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
        type: BottomNavigationBarType.fixed, // Taake icons move na karein
        backgroundColor: const Color(0xFF0D47A1),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        showSelectedLabels: false, // Labels hide karne ke liye
        showUnselectedLabels: false,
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF0D47A1)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Header
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios_new, color: Colors.blueAccent, size: 22),
                    ),
                    const SizedBox(width: 15),
                    const Text(
                      "Task Details",
                      style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),

                const SizedBox(height: 50),

                /// 🔹 Dynamic Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.taskData['title'] ?? "No Title",
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(Icons.edit_note, color: Colors.white70, size: 32),
                  ],
                ),

                const SizedBox(height: 12),

                /// 🔹 Dynamic Date & Time
                Row(
                  children: [
                    const Icon(Icons.calendar_month, size: 18, color: Colors.white60),
                    const SizedBox(width: 6),
                    Text(
                      "${widget.taskData['date'] ?? "Today"} | ",
                      style: const TextStyle(color: Colors.white60, fontSize: 16),
                    ),
                    const Icon(Icons.access_time, size: 18, color: Colors.white60),
                    const SizedBox(width: 6),
                    Text(
                      widget.taskData['time'] ?? "No Time",
                      style: const TextStyle(color: Colors.white60, fontSize: 16),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                const Divider(color: Colors.white24, thickness: 1),
                const SizedBox(height: 25),

                /// 🔹 Dynamic Description
                Text(
                  widget.taskData['description']?.isEmpty ?? true
                      ? "No description provided for this task."
                      : widget.taskData['description'],
                  style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.6),
                ),

                const Spacer(),

                /// Action Buttons
                /// ✅ Action Buttons (Updated Section)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 1. DONE BUTTON
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          // 1. Provider call karke status change karein
                          Provider.of<TaskProvider>(context, listen: false)
                              .toggleStatusByTitle(widget.taskData['title']);

                          // 2. Pehle current screen (Details) ko band karein
                          Navigator.pop(context);

                          // 3. Phir seedha "CompleteAndIncompleteTasks" screen par bhej dein
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CompleteAndIncompleteTasks(),
                            ),
                          );

                          // 4. Message dikhayein
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Task Completed! Showing Status Screen...")),
                          );
                        },
                        child: buildActionButton(Icons.check_circle_outline, "Done", Colors.tealAccent),
                      ),
                    ),

                    // 2. DELETE BUTTON
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          // Provider call karein delete karne ke liye
                          Provider.of<TaskProvider>(context, listen: false)
                              .deleteTaskByTitle(widget.taskData['title']);

                          // Task delete karne ke baad wapas pichli screen par chale jayein
                          Navigator.pop(context);
                        },
                        child: buildActionButton(Icons.delete_outline, "Delete", Colors.redAccent),
                      ),
                    ),

                    // 3. PIN BUTTON
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Provider.of<TaskProvider>(context, listen: false)
                              .togglePinStatus(widget.taskData['title']);
                          // 2. Wapas Task List Screen par bhejne ke liye pop karein
                          Navigator.pop(context);




                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Pin Status Updated!")),
                          );


                        },
                        child: Consumer<TaskProvider>( // Consumer lagane se button ka rang foran badal jayega
                          builder: (context, provider, child) {
                            // Pata karo ke ye wala task pinned hai ya nahi
                            final currentTask = provider.allTasks.firstWhere(
                                  (t) => t['title'] == widget.taskData['title'],
                              orElse: () => widget.taskData,
                            );
                            bool isPinned = currentTask['isPinned'] ?? false;

                            return buildActionButton(
                                isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                                isPinned ? "Pinned" : "Pin",
                                isPinned ? Colors.amberAccent : Colors.white60
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Is function ko Expanded se nikaal dein kyunke humne upar GestureDetector ko Expanded mein rakha hai
  Widget buildActionButton(IconData icon, String label, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}