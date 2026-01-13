import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ride_model.dart';
import 'ride_completed_screen.dart';

class RideInProgressScreen extends StatelessWidget {
  final RideModel ride;

  const RideInProgressScreen({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ride in Progress'),
        backgroundColor: const Color(0xFF1D68A0),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_car, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                'Ride is ongoing...',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 14),
                ),
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('rides')
                      .doc(ride.id)
                      .update({'status': 'completed'});

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RideCompletedScreen(ride: ride),
                    ),
                  );
                },
                child: const Text(
                  'End Ride',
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
