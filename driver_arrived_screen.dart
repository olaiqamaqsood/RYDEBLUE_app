import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ride_model.dart';
import 'ride_in_progress_screen.dart';

class DriverArrivedScreen extends StatelessWidget {
  final RideModel ride;

  const DriverArrivedScreen({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arrived at Pickup'),
        backgroundColor: const Color(0xFF1D68A0),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, size: 80, color: Colors.green),
              const SizedBox(height: 20),
              const Text(
                'You have arrived at pickup location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D68A0),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 14),
                ),
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('rides')
                      .doc(ride.id)
                      .update({'status': 'started'});

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RideInProgressScreen(ride: ride),
                    ),
                  );
                },
                child: const Text(
                  'Start Ride',
                  style: TextStyle(color: Colors.white),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
