import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver_model.dart';
import 'driver_profile_screen.dart';

class SignupScreen extends StatefulWidget {
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final Color primaryBlue = const Color(0xFF1D68A0);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String errorText = '';
  bool isLoading = false;

  // ✅ Gender field
  String gender = 'Male'; // default value

  Future<void> signUp({required bool isDriver}) async {
    setState(() => errorText = '');

    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String phone = phoneController.text.trim();
    String password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty || gender.isEmpty) {
      setState(() => errorText = 'Please fill out all fields');
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1️⃣ Create Firebase Auth user
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(email: email, password: password);

      String uid = userCredential.user!.uid;

      if (isDriver) {
        // 2️⃣ Save driver data
        DriverModel driver = DriverModel(
          id: uid,
          name: name,
          email: email,
          phone: phone,
          vehicleNumber: '',
          vehicleType: '',
          licenseNumber: '',
          cnic: '',
          cnicImage: '',
          licenseImage: '',
          vehicleImage: '',
          verificationStatus: 'pending',
          profileImage: '',
        );

        // Add gender to Firestore
        Map<String, dynamic> driverMap = driver.toMap();
        driverMap['gender'] = gender;

        await _firestore.collection('drivers').doc(uid).set(driverMap);
      } else {
        // 2️⃣ Save normal user data
        await _firestore.collection('users').doc(uid).set({
          'username': name,
          'email': email,
          'phone': phone,
          'gender': gender, // ✅ Store gender
          'createdAt': Timestamp.now(),
        });
      }

      // Navigate after signup
      if (isDriver) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DriverProfileScreen(driver: DriverModel.fromMap({
              'name': name,
              'email': email,
              'phone': phone,
              'vehicleNumber': '',
              'vehicleType': '',
              'licenseNumber': '',
              'cnic': '',
              'cnicImage': '',
              'licenseImage': '',
              'vehicleImage': '',
              'verificationStatus': 'pending',
              'profileImage': '',
              'gender': gender, // ✅ Pass gender to profile
            }, uid)),
          ),
        );
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      setState(() => errorText = e.message ?? 'Signup failed');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Signup',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 40),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // ✅ Gender dropdown
            DropdownButtonFormField<String>(
              value: gender,
              decoration: InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: const [
                DropdownMenuItem(value: 'Male', child: Text('Male')),
                DropdownMenuItem(value: 'Female', child: Text('Female')),
                DropdownMenuItem(value: 'Other', child: Text('Other')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => gender = value);
                }
              },
            ),

            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => signUp(isDriver: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text('Sign Up as User', style: GoogleFonts.poppins(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => signUp(isDriver: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text('Sign Up as Driver', style: GoogleFonts.poppins(color: Colors.white)),
                  ),
                ),
              ],
            ),

            if (errorText.isNotEmpty) ...[
              const SizedBox(height: 12),
              Center(
                child: Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 14)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
