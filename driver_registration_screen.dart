import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/driver_model.dart';
import 'package:fluttertoast/fluttertoast.dart';

class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() =>
      _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  // Controllers
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController cnicController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController vehicleTypeController = TextEditingController();
  TextEditingController vehicleNumberController = TextEditingController();
  TextEditingController licenseNumberController = TextEditingController();

  File? cnicImageFile;
  File? licenseImageFile;
  File? vehicleImageFile;

  // Pick image from gallery
  Future<File?> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }

  // Upload file to Firebase Storage
  Future<String> uploadFile(File file, String path) async {
    final ref = FirebaseStorage.instance.ref().child(path);
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> registerDriver() async {
    if (!_formKey.currentState!.validate()) return;

    if (cnicImageFile == null ||
        licenseImageFile == null ||
        vehicleImageFile == null) {
      Fluttertoast.showToast(msg: 'Please upload all required images');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Upload documents
      String cnicUrl =
          await uploadFile(cnicImageFile!, 'drivers/${user.uid}/cnic.jpg');
      String licenseUrl =
          await uploadFile(licenseImageFile!, 'drivers/${user.uid}/license.jpg');
      String vehicleUrl =
          await uploadFile(vehicleImageFile!, 'drivers/${user.uid}/vehicle.jpg');

DriverModel driver = DriverModel(
  id: user.uid,
  name: nameController.text.trim(),
  phone: phoneController.text.trim(),
  email: emailController.text.trim(),
  cnic: cnicController.text.trim(),
  vehicleType: vehicleTypeController.text.trim(),
  vehicleNumber: vehicleNumberController.text.trim(),
  licenseNumber: licenseNumberController.text.trim(),
  cnicImage: cnicUrl,
  licenseImage: licenseUrl,
  vehicleImage: vehicleUrl,
  profileImage: '', // optional
  verificationStatus: 'pending', // ✅ important
);



      // Save to Firestore
      await FirebaseFirestore.instance
          .collection('drivers')
          .doc(user.uid)
          .set(driver.toMap());

      Fluttertoast.showToast(msg: 'Driver registered! Pending verification');

      Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Driver Registration', style: GoogleFonts.poppins()),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Name
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter name' : null,
              ),
              const SizedBox(height: 10),

              // Email
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter email' : null,
              ),
              const SizedBox(height: 10),

              // Phone
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter phone' : null,
              ),
              const SizedBox(height: 10),

              // CNIC
              TextFormField(
                controller: cnicController,
                decoration: const InputDecoration(labelText: 'CNIC Number'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter CNIC' : null,
              ),
              const SizedBox(height: 10),

              // Vehicle Type
              TextFormField(
                controller: vehicleTypeController,
                decoration: const InputDecoration(labelText: 'Vehicle Type'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter vehicle type' : null,
              ),
              const SizedBox(height: 10),

              // Vehicle Number
              TextFormField(
                controller: vehicleNumberController,
                decoration:
                    const InputDecoration(labelText: 'Vehicle Number'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter vehicle number' : null,
              ),
              const SizedBox(height: 10),

              // License Number
              TextFormField(
                controller: licenseNumberController,
                decoration:
                    const InputDecoration(labelText: 'License Number'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter license number' : null,
              ),
              const SizedBox(height: 20),

              // Image Upload Buttons
              ElevatedButton(
                  onPressed: () async {
                    cnicImageFile = await pickImage();
                  },
                  child: const Text('Upload CNIC Image')),
              const SizedBox(height: 10),
              ElevatedButton(
                  onPressed: () async {
                    licenseImageFile = await pickImage();
                  },
                  child: const Text('Upload License Image')),
              const SizedBox(height: 10),
              ElevatedButton(
                  onPressed: () async {
                    vehicleImageFile = await pickImage();
                  },
                  child: const Text('Upload Vehicle Image')),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: registerDriver,
                  child: const Text('Register as Driver'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
