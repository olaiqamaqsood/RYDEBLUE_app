import 'package:flutter/material.dart';
import '../models/driver_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_driver_verification.dart';
import 'driver_incoming_ride_screen.dart';

class DriverProfileScreen extends StatefulWidget {
  final DriverModel driver;
  const DriverProfileScreen({super.key, required this.driver});

  @override
  State<DriverProfileScreen> createState() => _DriverProfileScreenState();
}

class _DriverProfileScreenState extends State<DriverProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late DriverModel driver;
  final Color primaryBlue = const Color(0xFF1D68A0);

  @override
  void initState() {
    super.initState();
    driver = widget.driver;
    _listenDriverUpdates();
  }

  // 🔄 Real-time driver updates
  void _listenDriverUpdates() {
    _firestore
        .collection('drivers')
        .doc(driver.id)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        setState(() {
          driver = DriverModel.fromMap(snapshot.data()!, snapshot.id);
        });
      }
    });
  }

  Future<void> requestVerification() async {
    await _firestore.collection('drivers').doc(driver.id).update({
      'verificationStatus': 'pending',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Verification requested. Admin will review it.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicleImage =
        driver.vehicleImage.isNotEmpty ? NetworkImage(driver.vehicleImage) : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          driver.name,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryBlue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // 🧪 Admin Panel (testing only)
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Open Admin Panel',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminDriverVerificationScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: vehicleImage,
              child: vehicleImage == null
                  ? Icon(Icons.person, size: 50, color: primaryBlue)
                  : null,
            ),
            const SizedBox(height: 16),

            Text(
              driver.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // ================= VERIFIED DRIVER =================
            if (driver.verificationStatus == 'verified') ...[
              const Icon(Icons.verified, color: Colors.green, size: 32),
              const SizedBox(height: 6),
              const Text(
                'Verified Driver',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              // 🚕 Incoming Ride Button
              ElevatedButton.icon(
                icon: const Icon(Icons.local_taxi, color: Colors.white),
                label: const Text(
                  'View Incoming Rides',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DriverIncomingRideScreen(
                        driverId: driver.id,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Waiting for ride requests...',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ]

            // ================= UNVERIFIED DRIVER =================
            else ...[
              const Text(
                'Pending Verification',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: requestVerification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                ),
                child: const Text(
                  'Request Verification',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
