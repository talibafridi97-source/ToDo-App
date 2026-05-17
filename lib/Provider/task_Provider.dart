import 'package:flutter/material.dart';

class TaskProvider with ChangeNotifier {
  // Main list jahan data save hota hai
  List<Map<String, dynamic>> _allTasks = [];

  // 1. Saari tasks ko filter aur sort karke dikhayega
  List<Map<String, dynamic>> get allTasks {
    List<Map<String, dynamic>> tasks = List.from(_allTasks);
    // Sorting Logic: Jo pinned hai wo pehle (0 pehle aata hai 1 se)
    tasks.sort((a, b) {
      int aPinned = (a['isPinned'] ?? false) ? 0 : 1;
      int bPinned = (b['isPinned'] ?? false) ? 0 : 1;
      return aPinned.compareTo(bPinned);
    });
    return tasks;
  }

  // 2. Incomplete tasks mein bhi Pinned top par honge
  List<Map<String, dynamic>> get incompleteTasks {
    List<Map<String, dynamic>> tasks = _allTasks.where((task) => task['isDone'] == false).toList();
    tasks.sort((a, b) {
      int aPinned = (a['isPinned'] ?? false) ? 0 : 1;
      int bPinned = (b['isPinned'] ?? false) ? 0 : 1;
      return aPinned.compareTo(bPinned);
    });
    return tasks;
  }

  // 3. Completed tasks filter
  List<Map<String, dynamic>> get completedTasks =>
      _allTasks.where((task) => task['isDone'] == true).toList();

  // --- FUNCTIONS ---

  // 4. Naya task add karne ke liye
  void addTask(Map<String, dynamic> newTask) {
    if (!newTask.containsKey('isDone')) newTask['isDone'] = false;
    if (!newTask.containsKey('isPinned')) newTask['isPinned'] = false;

    _allTasks.add(newTask);
    notifyListeners();
  }

  // 5. Delete Task
  void deleteTaskByTitle(String title) {
    _allTasks.removeWhere((task) => task['title'] == title);
    notifyListeners();
  }

  // 6. Pin/Unpin logic
  void togglePinStatus(String title) {
    final index = _allTasks.indexWhere((task) => task['title'] == title);
    if (index != -1) {
      bool currentStatus = _allTasks[index]['isPinned'] ?? false;
      _allTasks[index]['isPinned'] = !currentStatus;
      notifyListeners();
    }
  }

  // 7. Done/Undone logic
  void toggleStatusByTitle(String title) {
    final index = _allTasks.indexWhere((task) => task['title'] == title);
    if (index != -1) {
      _allTasks[index]['isDone'] = !(_allTasks[index]['isDone'] ?? false);
      notifyListeners();
    }
  }
}