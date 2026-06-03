// ignore_for_file: deprecated_member_use, use_key_in_widget_constructors, unused_local_variable

import 'package:flutter/material.dart';
import '../../data/services/alarm_service.dart';

class TimeScreen extends StatefulWidget {
  @override
  State<TimeScreen> createState() => _TimeScreenState();
}

class _TimeScreenState extends State<TimeScreen> {
  TimeOfDay selectedTime = TimeOfDay.now();

  String fromZone = "WIB";
  String toZone = "London";

  String result = "";

  TimeOfDay? alarmTime;
  final alarmNameController = TextEditingController();

  Map<String, int> timeZones = {
    "WIB": 7,
    "WITA": 8,
    "WIT": 9,
    "London": 0,
    "New York": -4,
  };

  // ===== TIME =====
  void pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  void convertTime() {
    int diff = timeZones[toZone]! - timeZones[fromZone]!;

    int newHour = selectedTime.hour + diff;

    if (newHour < 0) newHour += 24;
    if (newHour >= 24) newHour -= 24;

    setState(() {
      result =
          "${newHour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')} ($toZone)";
    });
  }

  // ===== ALARM =====
  void pickAlarmTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() => alarmTime = picked);
    }
  }

  void setAlarm() {
    if (alarmTime == null || alarmNameController.text.isEmpty) return;

    AlarmService.addAlarm(
      AlarmModel(
        time: alarmTime!,
        title: alarmNameController.text,
      ),
      context,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Alarm berhasil disimpan")),
    );

    alarmNameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Colors.blue;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Time & Alarm"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== TIME CARD =====
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Time Converter",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: pickTime,
                    child:
                        Text("Pilih Waktu: ${selectedTime.format(context)}"),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField(
                    value: fromZone,
                    items: timeZones.keys
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text("Dari: $e"),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => fromZone = val!),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField(
                    value: toZone,
                    items: timeZones.keys
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text("Ke: $e"),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => toZone = val!),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: convertTime,
                    child: const Text("Convert"),
                  ),

                  const SizedBox(height: 12),

                  if (result.isNotEmpty)
                    Text(result,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== ALARM CARD =====
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Pet Care Alarm",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 16),

                  TextField(
                    controller: alarmNameController,
                    decoration: const InputDecoration(
                      labelText: "Nama Alarm",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: pickAlarmTime,
                    child: Text(
                      alarmTime == null
                          ? "Pilih Waktu Alarm"
                          : "Alarm: ${alarmTime!.format(context)}",
                    ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: setAlarm,
                    child: const Text("Simpan Alarm"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
          ),
        ],
      ),
      child: child,
    );
  }
}