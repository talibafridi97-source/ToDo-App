import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../Services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> _allTasks = [];

  String? get _uid => _auth.currentUser?.uid;

  List<Map<String, dynamic>> get allTasks {
    List<Map<String, dynamic>> tasks = List.from(_allTasks);
    tasks.sort((a, b) {
      bool aPinned = a['isPinned'] ?? false;
      bool bPinned = b['isPinned'] ?? false;
      if (aPinned && !bPinned) return -1;
      if (!aPinned && bPinned) return 1;
      return 0;
    });
    return tasks;
  }

  List<Map<String, dynamic>> get incompleteTasks => allTasks.where((task) => task['isDone'] == false).toList();
  List<Map<String, dynamic>> get completedTasks => _allTasks.where((task) => task['isDone'] == true).toList();

  Future<void> fetchTasks() async {
    final currentUid = _uid;
    if (currentUid == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(currentUid)
          .collection('tasks')
          .orderBy('createdAt', descending: true)
          .get();

      _allTasks = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'id': doc.id,
        };
      }).toList();

      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching tasks: $e");
    }
  }

  Future<String?> addTask(Map<String, dynamic> newTask) async {
    final currentUid = _uid;
    if (currentUid == null) return null;

    try {
      final taskToUpload = {
        'title': newTask['title'] ?? 'Untitled',
        'description': newTask['description'] ?? '',
        'time': newTask['time'] ?? '',
        'date': newTask['date'] ?? '',
        'isDone': false,
        'isPinned': false,
        'createdAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore
          .collection('users')
          .doc(currentUid)
          .collection('tasks')
          .add(taskToUpload);

      final localTask = {
        ...taskToUpload,
        'id': docRef.id,
        'createdAt': Timestamp.now(),
      };
      
      _allTasks.insert(0, localTask);
      notifyListeners();
      return docRef.id;
    } catch (e) {
      debugPrint("Firestore Error adding task: $e");
      return null;
    }
  }

  Future<bool> deleteTaskById(String id) async {
    final currentUid = _uid;
    if (currentUid == null) return false;

    try {
      await _firestore.collection('users').doc(currentUid).collection('tasks').doc(id).delete();
      
      // ✅ Cancel notification when task is deleted
      NotificationService.cancelNotification(id.hashCode.abs());
      
      _allTasks.removeWhere((task) => task['id'] == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error deleting task: $e");
      return false;
    }
  }

  Future<bool> updateTask(String id, String newTitle, String newDescription, String newDate, String newTime) async {
    final currentUid = _uid;
    if (currentUid == null) return false;

    try {
      await _firestore.collection('users').doc(currentUid).collection('tasks').doc(id).update({
        'title': newTitle,
        'description': newDescription,
        'date': newDate,
        'time': newTime,
      });

      final index = _allTasks.indexWhere((task) => task['id'] == id);
      if (index != -1) {
        _allTasks[index]['title'] = newTitle;
        _allTasks[index]['description'] = newDescription;
        _allTasks[index]['date'] = newDate;
        _allTasks[index]['time'] = newTime;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint("Error updating task: $e");
      return false;
    }
  }

  Future<void> togglePinStatus(String id, bool currentStatus) async => _updateField(id, 'isPinned', !currentStatus);
  
  Future<void> toggleStatusByTitle(String id, bool currentStatus) async {
    await _updateField(id, 'isDone', !currentStatus);
    // ✅ If task is marked as done, cancel the notification
    if (!currentStatus == true) {
      NotificationService.cancelNotification(id.hashCode.abs());
    }
  }

  Future<void> _updateField(String id, String field, dynamic value) async {
    final currentUid = _uid;
    if (currentUid == null) return;
    try {
      await _firestore.collection('users').doc(currentUid).collection('tasks').doc(id).update({field: value});
      final index = _allTasks.indexWhere((task) => task['id'] == id);
      if (index != -1) {
        _allTasks[index][field] = value;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating field $field: $e");
    }
  }
}
