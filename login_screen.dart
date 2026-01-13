import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';
import 'driver_profile_screen.dart';
import '../models/driver_model.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final Color primaryBlue = const Color(0xFF1D68A0);

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String errorText = '';
  bool isLoading = false;

  // ✅ Login function
  Future<void> loginUser({required bool isDriver}) async {
    setState(() => errorText = '');
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => errorText = 'Please fill out all fields');
      return;
    }

    setState(() => isLoading = true);

    try {
      UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(email: email, password: password);

      String uid = userCredential.user!.uid;

      if (isDriver) {
        // 🔹 Driver login flow
        DocumentSnapshot driverDoc = await _firestore.collection('drivers').doc(uid).get();
        if (driverDoc.exists) {
          final driverData = driverDoc.data() as Map<String, dynamic>;
          final driver = DriverModel.fromMap(driverData, uid);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DriverProfileScreen(driver: driver),
            ),
          );
        } else {
          setState(() => errorText = 'Driver account not found');
        }
      } else {
        // 🔹 Normal user login flow
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
          );
        } else {
          setState(() => errorText = 'User account not found');
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() => errorText = e.message ?? 'Login failed');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset('assets/welcome.png', width: 260),
            const SizedBox(height: 40),
            Text(
              'Welcome',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Have a better sharing experience',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 30),

            if (errorText.isNotEmpty)
              Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 14)),
            if (errorText.isNotEmpty) const SizedBox(height: 16),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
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
            const SizedBox(height: 30),

            // ✅ Two buttons for separate login
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => loginUser(isDriver: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Login as User',
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => loginUser(isDriver: true),
                    style: ElevatedButton.styleFrom(
                       backgroundColor: primaryBlue, // ✅ Use theme blue
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Login as Driver',
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/signup'),
              child: Text(
                'Create an Account',
                style: GoogleFonts.poppins(fontSize: 16, color: primaryBlue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
