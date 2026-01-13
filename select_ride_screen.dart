import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';

import '../models/ride_model.dart';
import 'finding_driver_screen.dart';

class SelectRideScreen extends StatelessWidget {
  final LatLng from;
  final LatLng to;

  const SelectRideScreen({
    super.key,
    required this.from,
    required this.to,
  });

  final Color primaryBlue = const Color(0xFF1D68A0);

  // 📏 Distance in KM
  double calculateDistance() {
    const Distance distance = Distance();
    return distance.as(
      LengthUnit.Kilometer,
      from,
      to,
    );
  }

  // 💰 Fare Calculation
  double calculateFare(double km) {
    const double baseFare = 100;
    const double perKmRate = 50;
    return baseFare + (km * perKmRate);
  }

  @override
  Widget build(BuildContext context) {
    final double distanceKm = calculateDistance();
    final double fare = calculateFare(distanceKm);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Confirm Ride',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _infoTile('Distance', '${distanceKm.toStringAsFixed(2)} km'),
            _infoTile('Estimated Fare', 'Rs ${fare.toStringAsFixed(0)}'),

            const SizedBox(height: 30),

            // 🚕 CONFIRM RIDE BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;

                  final rideDoc =
                      FirebaseFirestore.instance.collection('rides').doc();

                  final RideModel ride = RideModel(
                    id: rideDoc.id,
                    userId: user.uid,
                    from: GeoPoint(from.latitude, from.longitude),
                    to: GeoPoint(to.latitude, to.longitude),
                    distance: distanceKm,
                    fare: fare,
                    status: 'searching',
                  );

                  await rideDoc.set(ride.toMap());

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FindingDriverScreen(rideId: rideDoc.id),
                    ),
                  );
                },
                child: const Text(
                  'Confirm Ride',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ℹ️ INFO TILE
  Widget _infoTile(String title, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(value),
      ),
    );
  }
}
