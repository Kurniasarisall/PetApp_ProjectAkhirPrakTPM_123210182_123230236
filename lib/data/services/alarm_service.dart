// ignore_for_file: unused_field, deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';

class AlarmModel {
  final TimeOfDay time;
  final String title;

  AlarmModel({required this.time, required this.title});
}

class AlarmService {
  static final List<AlarmModel> _alarms = [];
  static Timer? _timer;

  static void addAlarm(AlarmModel alarm, BuildContext context) {
    _alarms.add(alarm);
    _startListener(context);
  }

  static void _startListener(BuildContext context) {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = TimeOfDay.now();

      for (var alarm in _alarms) {
        if (now.hour == alarm.time.hour && now.minute == alarm.time.minute) {
          _showOverlay(context, alarm.title);
        }
      }
    });
  }

  static OverlayEntry? _overlayEntry;
  static bool _isShowing = false;

  static void _showOverlay(BuildContext context, String title) {
    if (_isShowing) return; // cegah double show

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(title, style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    _isShowing = true;

    Future.delayed(const Duration(seconds: 3), () {
      _removeOverlay();
    });
  }

  static void _removeOverlay() {
    if (_overlayEntry != null && _isShowing) {
      _overlayEntry!.remove();
      _overlayEntry = null;
      _isShowing = false;
    }
  }
}
