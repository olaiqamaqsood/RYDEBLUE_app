import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ride_model.dart';
import '../models/driver_model.dart';
import 'chat_screen.dart';

class RideAssignedScreen extends StatelessWidget {
  final RideModel ride;
  final DriverModel driver;

  const RideAssignedScreen({
    super.key,
    required this.ride,
    required this.driver,
  });

  final Color primaryBlue = const Color(0xFF1D68A0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Driver Assigned',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('rides')
            .doc(ride.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data['status'];

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _driverCard(),
                const SizedBox(height: 20),

                _statusWidget(status),

                const Spacer(),

                // 💬 CHAT BUTTON
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.chat, color: Colors.white),
                  label: const Text(
                    'Chat with Driver',
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          rideId: ride.id,
                          role: 'rider',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🚖 DRIVER INFO CARD
  Widget _driverCard() {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: const CircleAvatar(
          radius: 28,
          child: Icon(Icons.person, size: 28),
        ),
        title: Text(
          driver.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${driver.vehicleType} • ${driver.vehicleNumber}',
        ),
        trailing: const Icon(Icons.phone, color: Colors.green),
      ),
    );
  }

  // 🔄 STATUS TEXT
  Widget _statusWidget(String status) {
    String text;

    switch (status) {
      case 'accepted':
        text = 'Driver is on the way 🚗';
        break;
      case 'arrived':
        text = 'Driver has arrived 📍';
        break;
      case 'started':
        text = 'Ride in progress 🛣️';
        break;
      case 'completed':
        text = 'Ride completed ✅';
        break;
      default:
        text = 'Waiting for driver response...';
    }

    return Center(
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
