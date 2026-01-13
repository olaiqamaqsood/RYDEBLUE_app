import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:rydeblue_app/screens/select_ride_screen.dart'; // ✅ Explicit package import

class SelectLocationScreen extends StatefulWidget {
  const SelectLocationScreen({super.key});

  @override
  State<SelectLocationScreen> createState() => _SelectLocationScreenState();
}

class _SelectLocationScreenState extends State<SelectLocationScreen> {
  final Color primaryBlue = const Color(0xFF1D68A0);

  LatLng? fromLocation;
  LatLng? toLocation;

  String fromAddress = 'Fetching current location...';
  String toAddress = '';

  final TextEditingController toController = TextEditingController();
  List<dynamic> searchResults = [];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // 📍 Get current location
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    fromLocation = LatLng(position.latitude, position.longitude);
    fromAddress =
        'Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}';

    setState(() {});
  }

  // 🔎 Search destination using OSM Nominatim
  Future<void> searchLocation(String query) async {
    if (query.isEmpty) return;

    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=$query&format=json');

    final response = await http.get(
      url,
      headers: {'User-Agent': 'rydeblue-app'},
    );

    if (response.statusCode == 200) {
      setState(() {
        searchResults = json.decode(response.body);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Location',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // 🗺️ MAP
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                center: fromLocation ?? const LatLng(31.5204, 74.3587),
                zoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.rydeblue.app',
                ),
                MarkerLayer(
                  markers: [
                    if (fromLocation != null)
                      Marker(
                        point: fromLocation!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.my_location,
                            color: Colors.blue, size: 30),
                      ),
                    if (toLocation != null)
                      Marker(
                        point: toLocation!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on,
                            color: Colors.red, size: 35),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // 📍 FROM / TO PANEL
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // FROM
                Text(
                  'From',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: primaryBlue),
                ),
                const SizedBox(height: 6),
                Text(fromAddress),

                const SizedBox(height: 16),

                // TO
                Text(
                  'To',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: primaryBlue),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: toController,
                  decoration: const InputDecoration(
                    hintText: 'Search destination',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: searchLocation,
                ),

                // SEARCH RESULTS
                if (searchResults.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final place = searchResults[index];
                      return ListTile(
                        title: Text(place['display_name']),
                        onTap: () {
                          setState(() {
                            toAddress = place['display_name'];
                            toLocation = LatLng(
                              double.parse(place['lat']),
                              double.parse(place['lon']),
                            );
                            searchResults.clear();
                            toController.text = toAddress;
                          });
                        },
                      );
                    },
                  ),

                const SizedBox(height: 16),

                // CONFIRM BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (fromLocation != null && toLocation != null)
                        ? () {
                            // ✅ Navigate to SelectRideScreen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SelectRideScreen(
                                  from: fromLocation!,
                                  to: toLocation!,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Confirm Location',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
