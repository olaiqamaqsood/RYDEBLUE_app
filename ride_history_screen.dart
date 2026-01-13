import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  final Color primaryBlue = const Color(0xFF1D68A0);
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Ride History',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: primaryBlue,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Tabs: Upcoming, Completed, Cancelled
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _historyTab('Upcoming', 0),
                const SizedBox(width: 12),
                _historyTab('Completed', 1),
                const SizedBox(width: 12),
                _historyTab('Cancelled', 2),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Content Placeholder
          Expanded(
            child: Center(
              child: Text(
                selectedTab == 0
                    ? 'Upcoming Rides'
                    : selectedTab == 1
                        ? 'Completed Rides'
                        : 'Cancelled Rides',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // History Tab Widget
  Widget _historyTab(String title, int index) {
    final bool isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primaryBlue),
          ),
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.white : primaryBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
