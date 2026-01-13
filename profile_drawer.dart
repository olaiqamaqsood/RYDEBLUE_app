import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'profile_screen.dart';
import 'ride_history_screen.dart';
import 'address_screen.dart';
import 'complain_screen.dart'; // ✅ ADD THIS

class ProfileDrawer extends StatelessWidget {
  final Color primaryBlue = const Color(0xFF1D68A0);

  // Get the current logged-in user
  final User? currentUser = FirebaseAuth.instance.currentUser;

  ProfileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 🔹 Back Arrow
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 🔹 Profile Image
            Stack(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundImage: currentUser?.photoURL != null
                      ? NetworkImage(currentUser!.photoURL!)
                      : const AssetImage('assets/user.png') as ImageProvider,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: primaryBlue,
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 🔹 User Email
            Text(
              currentUser?.email ?? '',
              style: GoogleFonts.poppins(fontSize: 14),
            ),

            const SizedBox(height: 30),

            // 🔹 Drawer Items
            _drawerItem(
              context,
              icon: Icons.edit,
              title: 'Edit Profile',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(user: currentUser),
                  ),
                );
              },
            ),

            _drawerItem(
              context,
              icon: Icons.location_on,
              title: 'Address',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddressScreen(),
                  ),
                );
              },
            ),

            _drawerItem(
              context,
              icon: Icons.history,
              title: 'History',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RideHistoryScreen(),
                  ),
                );
              },
            ),

            _drawerItem(
              context,
              icon: Icons.report,
              title: 'Complain',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ComplainScreen(),
                  ),
                );
              },
            ),

            _drawerItem(
              context,
              icon: Icons.info,
              title: 'About Us',
              onTap: () => Navigator.pop(context),
            ),

            _drawerItem(
              context,
              icon: Icons.settings,
              title: 'Settings',
              onTap: () => Navigator.pop(context),
            ),

            _drawerItem(
              context,
              icon: Icons.help,
              title: 'Help & Support',
              onTap: () => Navigator.pop(context),
            ),

            _drawerItem(
              context,
              icon: Icons.logout,
              title: 'Logout',
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: primaryBlue),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 14),
      ),
      onTap: onTap,
    );
  }
}
