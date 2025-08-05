import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

void main() {
  runApp(ReminderApp());
}

class ReminderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Reminder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: ReminderHome(),
    );
  }
}

class ReminderHome extends StatefulWidget {
  @override
  _ReminderHomeState createState() => _ReminderHomeState();
}

class _ReminderHomeState extends State<ReminderHome> {
  String selectedDay = 'Monday';
  TimeOfDay? selectedTime;
  String selectedActivity = 'Wake up';

  Timer? timer;
  final AudioPlayer audioPlayer = AudioPlayer();

  final List<String> days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  final List<String> activities = [
    'Wake up',
    'Go to gym',
    'Breakfast',
    'Meetings',
    'Lunch',
    'Quick nap',
    'Go to library',
    'Dinner',
    'Go to sleep'
  ];

  @override
  void dispose() {
    timer?.cancel();
    audioPlayer.dispose();
    super.dispose();
  }

  void pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  void startReminder() {
    if (selectedTime == null) return;

    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      if (now.weekday == days.indexOf(selectedDay) + 1 &&
          now.hour == selectedTime!.hour &&
          now.minute == selectedTime!.minute &&
          now.second == 0) {
        playChime();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reminder: $selectedActivity')),
        );
        timer.cancel();
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reminder set for $selectedDay at ${selectedTime!.format(context)}')),
    );
  }

  void playChime() async {
    await audioPlayer.play(AssetSource('chime.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Daily Reminder')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Day Selector
              DropdownButton<String>(
                value: selectedDay,
                items: days.map((day) {
                  return DropdownMenuItem(value: day, child: Text(day));
                }).toList(),
                onChanged: (value) => setState(() => selectedDay = value!),
              ),
              SizedBox(height: 20),

              // Time Picker
              ElevatedButton(
                onPressed: pickTime,
                child: Text(selectedTime == null
                    ? 'Pick Time'
                    : 'Time: ${selectedTime!.format(context)}'),
              ),
              SizedBox(height: 20),

              // Activity Selector
              DropdownButton<String>(
                value: selectedActivity,
                items: activities.map((activity) {
                  return DropdownMenuItem(value: activity, child: Text(activity));
                }).toList(),
                onChanged: (value) => setState(() => selectedActivity = value!),
              ),
              SizedBox(height: 40),

              // Set Reminder
              ElevatedButton(
                onPressed: startReminder,
                child: Text('Set Reminder'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
