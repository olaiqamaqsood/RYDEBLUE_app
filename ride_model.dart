import 'package:cloud_firestore/cloud_firestore.dart';

class RideModel {
  final String id;
  final String userId;

  final GeoPoint from;
  final GeoPoint to;

  final double distance;
  final double fare;
  final String status;
  final String? driverId;

  RideModel({
    required this.id,
    required this.userId,
    required this.from,
    required this.to,
    required this.distance,
    required this.fare,
    required this.status,
    this.driverId,
  });

  /// 🔹 Helper getters (IMPORTANT)
  double get fromLat => from.latitude;
  double get fromLng => from.longitude;
  double get toLat => to.latitude;
  double get toLng => to.longitude;

  factory RideModel.fromMap(Map<String, dynamic> map, String docId) {
    return RideModel(
      id: docId,
      userId: map['userId'],
      from: map['from'],
      to: map['to'],
      distance: (map['distance'] as num).toDouble(),
      fare: (map['fare'] as num).toDouble(),
      status: map['status'],
      driverId: map['driverId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'from': from,
      'to': to,
      'distance': distance,
      'fare': fare,
      'status': status,
      'driverId': driverId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
