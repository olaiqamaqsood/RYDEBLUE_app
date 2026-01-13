import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ride_model.dart';
import '../models/driver_model.dart';
import 'ride_assigned_screen.dart';

class FindingDriverScreen extends StatefulWidget {
  final String rideId;

  const FindingDriverScreen({
    super.key,
    required this.rideId,
  });

  @override
  State<FindingDriverScreen> createState() => _FindingDriverScreenState();
}

class _FindingDriverScreenState extends State<FindingDriverScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  RideModel? ride;

  @override
  void initState() {
    super.initState();
    _loadRideAndFindDriver();
  }

  // 📍 Load ride first
  Future<void> _loadRideAndFindDriver() async {
    final doc =
        await _firestore.collection('rides').doc(widget.rideId).get();

    if (!doc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ride not found')),
      );
      Navigator.pop(context);
      return;
    }

    ride = RideModel.fromMap(doc.data()!, doc.id);
    _findNearbyDriver();
  }

  // 🌍 Distance (Haversine)
  double calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const R = 6371;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLon = (lon2 - lon1) * pi / 180;

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) *
            cos(lat2 * pi / 180) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  Future<void> _findNearbyDriver() async {
    final snapshot = await _firestore
        .collection('drivers')
        .where('availability', isEqualTo: true)
        .get();

    if (snapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No drivers available nearby')),
      );
      Navigator.pop(context);
      return;
    }

    List<Map<String, dynamic>> driversWithDistance = [];

    for (var doc in snapshot.docs) {
      final driver = DriverModel.fromMap(doc.data(), doc.id);

      final distance = calculateDistance(
        ride!.from.latitude,
        ride!.from.longitude,
        driver.currentLat,
        driver.currentLng,
      );

      driversWithDistance.add({
        'driver': driver,
        'distance': distance,
      });
    }

    driversWithDistance
        .sort((a, b) => a['distance'].compareTo(b['distance']));

    final assignedDriver = driversWithDistance.first['driver'];

    await _firestore.collection('rides').doc(widget.rideId).update({
      'driverId': assignedDriver.id,
      'status': 'assigned',
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RideAssignedScreen(
          ride: ride!,
          driver: assignedDriver,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Finding nearby drivers...',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
