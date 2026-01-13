import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ride_model.dart';
import 'chat_screen.dart';

class DriverIncomingRideScreen extends StatelessWidget {
  final String driverId;

  const DriverIncomingRideScreen({
    super.key,
    required this.driverId,
  });

  final Color primaryBlue = const Color(0xFF1D68A0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Incoming Ride',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryBlue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('rides')
            .where('driverId', isEqualTo: driverId)
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No incoming ride requests',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final doc = snapshot.data!.docs.first;
          final ride = RideModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _rideInfoTile(
                  'Pickup Location',
                  '${ride.from.latitude}, ${ride.from.longitude}',
                ),
                _rideInfoTile(
                  'Drop-off Location',
                  '${ride.to.latitude}, ${ride.to.longitude}',
                ),
                _rideInfoTile(
                  'Fare',
                  'Rs ${ride.fare.toStringAsFixed(0)}',
                ),

                const SizedBox(height: 30),

                // ✅ ACCEPT
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('rides')
                        .doc(ride.id)
                        .update({
                      'status': 'accepted',
                    });

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          rideId: ride.id,
                          role: 'driver',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Accept Ride',
                    style: TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(height: 12),

                // ❌ REJECT
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('rides')
                        .doc(ride.id)
                        .update({
                      'driverId': null,
                      'status': 'searching',
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ride Rejected')),
                    );
                  },
                  child: const Text(
                    'Reject Ride',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _rideInfoTile(String title, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(value),
      ),
    );
  }
}
