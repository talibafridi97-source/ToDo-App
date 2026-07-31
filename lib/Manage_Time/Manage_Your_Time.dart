import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart'; // ✅ Step 1: Provider ko import kiya

import '../Complete_and_incomplete_tasks/Complete_and_Incomplete_tasks.dart';
import '../Provider/task_Provider.dart'; // ✅ Step 2: Apne TaskProvider ka sahi path import karein
import '../Services/notification_service.dart';
import '../Setting_Screen/Setting_Screen.dart';
import '../Task_List_Screen/Tast_List_Screen.dart';

class ManageYourTime extends StatelessWidget {
  const ManageYourTime({super.key});

  @override
  Widget build(BuildContext context) {
    return const ManageTimePage();
  }
}

class ManageTimePage extends StatefulWidget {
  const ManageTimePage({super.key});

  @override
  State<ManageTimePage> createState() => _ManageTimePageState();
}

class _ManageTimePageState extends State<ManageTimePage> {
  final int _selectedIndex = 2;

  // ✅ Step 3: Task Text ko read karne ke liye controller banaya
  final TextEditingController _taskController = TextEditingController();

  DateTime _focusedDate = DateTime(2023, 1, 20);
  DateTime _selectedDate = DateTime(2023, 1, 20);

  final List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysPast = date.difference(firstDayOfYear).inDays;
    return ((daysPast + firstDayOfYear.weekday - 1) / 7).floor() + 1;
  }

  void _previousMonth() {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + 1, 1);
    });
  }

  // ✅ Step 4: Controller ko dispose karna achhi practice hai
  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF004B93),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.white24, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF004B93),
          selectedItemColor: const Color(0xFF86E3CE),
          unselectedItemColor: Colors.white,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          currentIndex: _selectedIndex,
          onTap: (index) {
            if (index == _selectedIndex) return;

            if (index == 0) {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const CompleteAndIncompleteTasks())
              );
            } else if (index == 1) {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const TaskListScreen())
              );
            } else if (index == 3) {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen())
              );
            }
          },
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_filled, size: 28), label: ""),
            const BottomNavigationBarItem(icon: Icon(Icons.format_list_bulleted, size: 28), label: ""),
            BottomNavigationBarItem(
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month, size: 28),
                  const SizedBox(height: 4),
                  Container(
                    width: 16,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFF86E3CE),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                ],
              ),
              label: "",
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.settings, size: 28), label: ""),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Manage Your Time',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      _buildDynamicCalendarCard(),
                      const SizedBox(height: 25),
                      _buildTaskInputSection(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicCalendarCard() {
    final List<String> weekDaysHeaders = ['01', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

    int year = _focusedDate.year;
    int month = _focusedDate.month;

    DateTime firstDayOfMonth = DateTime(year, month, 1);
    int totalDaysInMonth = _getDaysInMonth(year, month);
    int leadingBlanks = firstDayOfMonth.weekday - 1;

    List<DateTime?> calendarGridCells = [];

    DateTime prevMonthData = DateTime(year, month, 0);
    int prevMonthTotalDays = prevMonthData.day;
    for (int i = leadingBlanks - 1; i >= 0; i--) {
      calendarGridCells.add(DateTime(year, month - 1, prevMonthTotalDays - i));
    }

    for (int i = 1; i <= totalDaysInMonth; i++) {
      calendarGridCells.add(DateTime(year, month, i));
    }

    int totalItems = calendarGridCells.length;
    int nextMonthDaysToAdd = (7 - (totalItems % 7)) % 7;
    if (totalItems + nextMonthDaysToAdd < 42) {
      nextMonthDaysToAdd += 42 - (totalItems + nextMonthDaysToAdd);
    }
    for (int i = 1; i <= nextMonthDaysToAdd; i++) {
      calendarGridCells.add(DateTime(year, month + 1, i));
    }

    List<List<DateTime>> rows = [];
    for (int i = 0; i < calendarGridCells.length; i += 7) {
      rows.add(calendarGridCells.sublist(i, i + 7).cast<DateTime>());
    }

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.25),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.lightBlueAccent, size: 20),
                onPressed: _previousMonth,
              ),
              const SizedBox(width: 20),
              Text(
                '${_months[month - 1]} $year',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 20),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.lightBlueAccent, size: 20),
                onPressed: _nextMonth,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDaysHeaders.map((day) {
              Color textColor = Colors.white70;
              if (day == 'Sa' || day == 'Su') textColor = Colors.lightBlueAccent;
              return SizedBox(
                width: 32,
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          Column(
            children: rows.map((weekRow) {
              int weekNum = _getWeekNumber(weekRow.first);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Container(
                      width: 32,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$weekNum',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ),
                    ...weekRow.asMap().entries.map((entry) {
                      int dayIdx = entry.key;
                      DateTime dayDate = entry.value;

                      bool isCurrentMonth = dayDate.month == _focusedDate.month;
                      bool isSelected = dayDate.year == _selectedDate.year &&
                          dayDate.month == _selectedDate.month &&
                          dayDate.day == _selectedDate.day;
                      bool isWeekend = (dayIdx == 5 || dayIdx == 6);

                      Color textColor = Colors.white;
                      if (isWeekend) textColor = Colors.lightBlueAccent;
                      if (!isCurrentMonth) textColor = textColor.withOpacity(0.35);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDate = dayDate;
                          });
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: isSelected
                              ? const BoxDecoration(
                            color: Color(0xFF00A2FF),
                            shape: BoxShape.circle,
                          )
                              : null,
                          alignment: Alignment.center,
                          child: Text(
                            '${dayDate.day}',
                            style: TextStyle(
                              color: isSelected ? Colors.white : textColor,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // 2. Dynamic Task Section Form
  Widget _buildTaskInputSection() {
    String formattedDateText = "${_selectedDate.day} ${_months[_selectedDate.month - 1]} ${_selectedDate.year}";
    String formattedDateValue = DateFormat('dd/MM/yyyy').format(_selectedDate);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set task for $formattedDateText',
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 45,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF072235),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.centerLeft,
                  child: TextField(
                    controller: _taskController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Task',
                      hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () async {
                  if (_taskController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please enter a task title first!")),
                    );
                    return;
                  }

                  final now = DateTime.now();
                  final pickedTime = TimeOfDay.now();
                  final storeTime = DateFormat.jm().format(DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute));

                  final newTask = {
                    "title": _taskController.text,
                    "description": "Added from Calendar screen.",
                    "time": storeTime,
                    "date": formattedDateValue,
                    "isDone": false,
                  };

                  final taskId = await Provider.of<TaskProvider>(context, listen: false).addTask(newTask);

                  if (taskId != null) {
                    try {
                      DateTime date = DateFormat('dd/MM/yyyy').parse(formattedDateValue);
                      DateTime scheduledDateTime = DateTime(
                        date.year, date.month, date.day,
                        pickedTime.hour, pickedTime.minute,
                      );
                      if (scheduledDateTime.isAfter(DateTime.now())) {
                        NotificationService.scheduleNotification(
                          taskId.hashCode.abs(),
                          "Task Reminder: ${_taskController.text}",
                          "Added from Calendar screen.",
                          scheduledDateTime,
                        );
                      }
                    } catch (e) {
                      debugPrint("Error scheduling notification: $e");
                    }
                  }

                  _taskController.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Task successfully saved for $formattedDateText!")),
                  );

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const TaskListScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF19B3FF),
                  minimumSize: const Size(100, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'submit',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}