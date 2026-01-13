import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver_model.dart';

class AdminDriverVerificationScreen extends StatefulWidget {
  const AdminDriverVerificationScreen({super.key});

  @override
  State<AdminDriverVerificationScreen> createState() =>
      _AdminDriverVerificationScreenState();
}

class _AdminDriverVerificationScreenState
    extends State<AdminDriverVerificationScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Color primaryBlue = const Color(0xFF1D68A0);

  // ✅ Verify driver
  Future<void> verifyDriver(DriverModel driver) async {
    await _firestore.collection('drivers').doc(driver.id).update({
      'verificationStatus': 'verified',
      'cnic': driver.cnic,
      'vehicleType': driver.vehicleType,
      'vehicleNumber': driver.vehicleNumber,
      'licenseNumber': driver.licenseNumber,
      'profileImage': driver.profileImage,
      'vehicleImage': driver.vehicleImage,
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Driver Verified!')));
  }

  // ❌ Reject driver
  Future<void> rejectDriver(String driverId) async {
    await _firestore
        .collection('drivers')
        .doc(driverId)
        .update({'verificationStatus': 'rejected'});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Driver Rejected!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Driver Verification'),
        backgroundColor: primaryBlue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('drivers')
            .where('verificationStatus', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final driverDocs = snapshot.data!.docs;
          if (driverDocs.isEmpty) {
            return const Center(
              child: Text(
                'No drivers pending verification',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final drivers = driverDocs
              .map((doc) => DriverModel.fromMap(
                  doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          return ListView.builder(
            itemCount: drivers.length,
            itemBuilder: (context, index) {
              final driver = drivers[index];

              // Use driver.profileImage if exists, else fallback to icon
              final profileImage = driver.profileImage.isNotEmpty
                  ? NetworkImage(driver.profileImage)
                  : null;

              final vehicleImage = driver.vehicleImage.isNotEmpty
                  ? NetworkImage(driver.vehicleImage)
                  : null;

              // Admin can edit driver info
              TextEditingController cnicController =
                  TextEditingController(text: driver.cnic);
              TextEditingController vehicleTypeController =
                  TextEditingController(text: driver.vehicleType);
              TextEditingController vehicleNumberController =
                  TextEditingController(text: driver.vehicleNumber);
              TextEditingController licenseController =
                  TextEditingController(text: driver.licenseNumber);

              return Card(
                margin: const EdgeInsets.all(10),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      // Driver basic info
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: primaryBlue.withOpacity(0.2),
                            backgroundImage: profileImage,
                            child: profileImage == null
                                ? Icon(Icons.person,
                                    size: 30, color: primaryBlue)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(driver.name,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                                Text(driver.email,
                                    style: const TextStyle(fontSize: 14)),
                                Text(driver.phone,
                                    style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Vehicle image
                      if (vehicleImage != null)
                        Image(
                          image: vehicleImage,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      const SizedBox(height: 10),

                      // Editable driver details
                      TextField(
                        controller: cnicController,
                        decoration:
                            const InputDecoration(labelText: 'CNIC Number'),
                        onChanged: (value) => driver.cnic = value,
                      ),
                      TextField(
                        controller: vehicleTypeController,
                        decoration:
                            const InputDecoration(labelText: 'Vehicle Type'),
                        onChanged: (value) => driver.vehicleType = value,
                      ),
                      TextField(
                        controller: vehicleNumberController,
                        decoration:
                            const InputDecoration(labelText: 'Vehicle Number'),
                        onChanged: (value) => driver.vehicleNumber = value,
                      ),
                      TextField(
                        controller: licenseController,
                        decoration:
                            const InputDecoration(labelText: 'License Number'),
                        onChanged: (value) => driver.licenseNumber = value,
                      ),
                      const SizedBox(height: 10),

                      // Action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: () => verifyDriver(driver),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text('Verify'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () => rejectDriver(driver.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
