import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Provider/task_Provider.dart';
import '../Task_List_Screen/Tast_List_Screen.dart';

class Addtaskpage extends StatefulWidget {
  const Addtaskpage({super.key});

  @override
  State<Addtaskpage> createState() => _AddtaskpageState();
}

class _AddtaskpageState extends State<Addtaskpage> {

  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController dateController = TextEditingController();


  // --- 1. Date Picker Function ---
  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        // Format: Day/Month/Year
        dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  // --- 2. Time Picker Function ---
  Future<void> _selectTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        timeController.text = picked.format(context); // Format: 10:00 AM
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      // SafeArea isliye taake status bar ke upar text na charhe
      body: SafeArea(
        child: Form(
          key : _formKey,
             child : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Search/Header Bar
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    height: 45,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Search by task title",
                        hintStyle: TextStyle(color: Colors.white60),
                        suffixIcon: Icon(Icons.search, color: Colors.white60),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
          
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25),
                  child: Text(
                    "Tasks List",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
          
                // 2. Dynamic Preview Card (Sirf aik bar!)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                      title: Text(
                        titleController.text.isEmpty ? "Client Meeting" : titleController.text,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      subtitle: Text(
                        dateController.text.isEmpty
                            ? "Tomorrow | 10:00 pm"
                            : "${dateController.text} | ${timeController.text}",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.blueAccent, size: 18),
                    ),
                  ),
                ),
          
                // 3. Bottom Input Form Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 30, bottom: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Task Input
                      buildInputField(
                        controller: titleController,
                        hint: "Task Title",
                        icon: Icons.check_box_outlined,
                        onChanged: (v) => setState(() {}),
                        validator: (value){
                          if(value == null || value.isEmpty){
                            return "please enter a title";
                          }
                          return null;
                        }
                      ),
          
                      // Description Input
                      buildInputField(
                        controller: descriptionController,
                        hint: "Description",
                        icon: Icons.notes,
                        isLongText: true,
                        validator: (value){

                          if(value == null || value.isEmpty){
                            return "please enter a description";
                          }
                          return null;
                        }
                      ),
          
                      // Date & Time Row
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: buildInputField(
                                controller: dateController,
                                hint: "Date",
                                icon: Icons.calendar_today_outlined,
                                isRow: true,
                                readOnly: true, // Keyboard nahi khulega
                                onTap: _selectDate, // Hamara function call hoga
                                validator: (value) => (value == null || value.isEmpty) ? "please enter a valide data" : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: buildInputField(
                                controller: timeController,
                                hint: "Time",
                                icon: Icons.access_time,
                                isRow: true,
                                readOnly: true, // Keyboard nahi khulega
                                onTap: _selectTime, // Hamara function call hoga
                                validator: (value) => (value == null || value.isEmpty) ? "please enter a valide time " : null,
                              ),
                            ),
                          ],
                        ),
                      ),
          
                      const SizedBox(height: 20),
          
                      // Action Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text("Cancel"),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  // 🔹 Sirf is line ko change karein:
                                  if (_formKey.currentState!.validate()) {

                                    // Agar validation pass ho jaye, tabhi Navigator.pop chale
                                    final task = {
                                      "title": titleController.text,
                                      "description": descriptionController.text,
                                      "time": timeController.text,
                                      "date": dateController.text,
                                      "isDone": false,
                                    };
                                    Provider.of<TaskProvider>(context, listen: false).addTask(task);
                                    Navigator.pop(context);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text("Create", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper function taake code repeat na ho aur saaf rahe
  Widget buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isLongText = false,
    bool isRow = false,
    bool readOnly = false, // Naya parameter
    VoidCallback? onTap,   // Naya parameter

    Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isRow ? 0 : 25, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.indigo.shade900,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextFormField(
          controller: controller,
          validator: validator,
          onChanged: onChanged,
          readOnly: readOnly, // Use readOnly here
          onTap: onTap,       // Use onTap here

          maxLines: isLongText ? 4 : 1,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: Icon(icon, color: Colors.white, size: 20),
            border: InputBorder.none,
            errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
          ),
        ),
      ),
    );
  }
}