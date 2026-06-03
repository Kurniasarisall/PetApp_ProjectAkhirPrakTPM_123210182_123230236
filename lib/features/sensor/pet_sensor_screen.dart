// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';

class PetSensorScreen extends StatefulWidget {
  const PetSensorScreen({super.key});

  @override
  State<PetSensorScreen> createState() => _PetSensorScreenState();
}

class _PetSensorScreenState extends State<PetSensorScreen> {
  StreamSubscription? accelSub;

  double movement = 0;
  String activity = "Santai";

  String latitude = "-";
  String longitude = "-";

  bool loadingLocation = false;

  @override
  void initState() {
    super.initState();
    listenAccelerometer();
    loadLocation();
  }

  void listenAccelerometer() {
    accelSub = accelerometerEvents.listen((event) {
      final total = (event.x.abs() + event.y.abs() + event.z.abs()) / 3;

      if (!mounted) return;

      setState(() {
        movement = total;

        if (total < 5) {
          activity = "Santai";
        } else if (total < 8) {
          activity = "Aktif";
        } else {
          activity = "Sangat aktif";
        }
      });
    });
  }

  Future<void> loadLocation() async {
    setState(() => loadingLocation = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (!mounted) return;
      setState(() => loadingLocation = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      setState(() => loadingLocation = false);
      return;
    }

    final pos = await Geolocator.getCurrentPosition();

    if (!mounted) return;

    setState(() {
      latitude = pos.latitude.toStringAsFixed(5);
      longitude = pos.longitude.toStringAsFixed(5);
      loadingLocation = false;
    });
  }

  Widget card({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: Colors.blue),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  @override
  void dispose() {
    accelSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (movement / 10).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(title: const Text("Pet Activity"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            card(
              title: "Aktivitas Gerak",
              icon: Icons.pets,
              child: Column(
                children: [
                  Text(
                    activity,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Nilai gerak: ${movement.toStringAsFixed(2)}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            card(
              title: "Lokasi Saat Ini",
              icon: Icons.location_on,
              child: Column(
                children: [
                  if (loadingLocation)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: CircularProgressIndicator(),
                    )
                  else ...[
                    Text("Latitude: $latitude"),
                    const SizedBox(height: 4),
                    Text("Longitude: $longitude"),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: loadLocation,
                    icon: const Icon(Icons.refresh),
                    label: const Text("Refresh Lokasi"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
