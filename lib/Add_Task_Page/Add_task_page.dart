import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../Provider/task_Provider.dart';
import '../Services/notification_service.dart';

class Addtaskpage extends StatefulWidget {
  final bool isEditMode;
  final Map<String, dynamic>? taskData;

  const Addtaskpage({
    super.key,
    this.isEditMode = false,
    this.taskData,
  });

  @override
  State<Addtaskpage> createState() => _AddtaskpageState();
}

class _AddtaskpageState extends State<Addtaskpage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController timeController;
  late TextEditingController dateController;
  bool _isSaving = false;

  final Color fieldBgColor = const Color(0xFF0D2137);
  final Color primaryBlue = const Color(0xFF1CB0F6);

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.isEditMode ? (widget.taskData?['title'] ?? "") : "");
    descriptionController = TextEditingController(text: widget.isEditMode ? (widget.taskData?['description'] ?? "") : "");
    timeController = TextEditingController(text: widget.isEditMode ? (widget.taskData?['time'] ?? "") : "");
    dateController = TextEditingController(text: widget.isEditMode ? (widget.taskData?['date'] ?? "") : "");
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    timeController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => dateController.text = DateFormat('dd/MM/yyyy').format(picked));
    }
  }

  Future<void> _selectTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        final dt = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
        timeController.text = DateFormat.jm().format(dt); // Format as 4:30 PM
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A80C0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        _buildTextField(titleController, "task", Icons.check_box_outlined),
                        const SizedBox(height: 20),
                        _buildTextField(descriptionController, "Description", Icons.notes, isLong: true),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(dateController, "Date", Icons.calendar_today, readOnly: true, onTap: _selectDate),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _buildTextField(timeController, "Time", Icons.access_time, readOnly: true, onTap: _selectTime),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  side: const BorderSide(color: Color(0xFF1CB0F6), width: 2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text("cancel", style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w500)),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _isSaving ? null : _saveTask,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryBlue,
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: _isSaving 
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                                  : Text(widget.isEditMode ? "update" : "create", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      final provider = Provider.of<TaskProvider>(context, listen: false);
      
      bool success = false;
      String? taskId;

      if (widget.isEditMode) {
        taskId = widget.taskData!['id'];
        NotificationService.cancelNotification(taskId.hashCode.abs());
        success = await provider.updateTask(
          taskId!, 
          titleController.text.trim(), 
          descriptionController.text.trim(),
          dateController.text.trim(),
          timeController.text.trim(),
        );
      } else {
        taskId = await provider.addTask({
          "title": titleController.text.trim(),
          "description": descriptionController.text.trim(),
          "time": timeController.text.trim(),
          "date": dateController.text.trim(),
        });
        success = taskId != null;
      }
      
      if (taskId != null) {
        await _scheduleTaskNotification(taskId);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.isEditMode ? "Task Updated Successfully" : "Task Created Successfully"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to save task. Please try again."),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _scheduleTaskNotification(String taskId) async {
    try {
      // ✅ Skip if date or time is not set
      String dateStr = dateController.text.trim();
      String timeStr = timeController.text.trim();
      
      if (dateStr.isEmpty || timeStr.isEmpty) {
        debugPrint("No date/time set — skipping notification scheduling.");
        return;
      }

      // Parse Date (dd/MM/yyyy) and Time (h:mm a)
      DateTime date = DateFormat('dd/MM/yyyy').parse(dateStr);
      DateTime time = DateFormat.jm().parse(timeStr);
      
      DateTime scheduledDateTime = DateTime(
        date.year, date.month, date.day,
        time.hour, time.minute
      );

      if (scheduledDateTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleNotification(
          taskId.hashCode.abs(),
          "⏰ Task Reminder: ${titleController.text}",
          descriptionController.text.isNotEmpty 
              ? descriptionController.text 
              : "Time to complete your task!",
          scheduledDateTime,
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("✅ Reminder set for ${DateFormat.jm().format(scheduledDateTime)}"),
              backgroundColor: Colors.blueAccent,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        debugPrint("✅ Notification scheduled for: $scheduledDateTime");
      } else {
        debugPrint("⚠️ Scheduled time is in the past — skipping notification.");
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("⚠️ Time is in the past, no reminder set."), backgroundColor: Colors.orange),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error scheduling notification: $e");
    }
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isLong = false, bool readOnly = false, VoidCallback? onTap}) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      maxLines: isLong ? 5 : 1,
      style: const TextStyle(color: Colors.white),
      validator: (v) => v == null || v.trim().isEmpty ? "Field required" : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white),
        filled: true,
        fillColor: fieldBgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
    );
  }
}
