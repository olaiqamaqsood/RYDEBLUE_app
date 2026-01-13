class DriverModel {
  final String id; // stays final
  String name;
  String email;
  String phone;
  String cnic;
  String vehicleType;
  String vehicleNumber;
  String licenseNumber;
  String profileImage; // optional
  String cnicImage;
  String licenseImage;
  String vehicleImage;
  String verificationStatus;

  // ✅ NEW FIELDS (for ride matching)
  double currentLat;
  double currentLng;
  bool availability;

  DriverModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.cnic,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.licenseNumber,
    this.profileImage = '',
    required this.cnicImage,
    required this.licenseImage,
    required this.vehicleImage,
    this.verificationStatus = 'pending',

    // ✅ defaults so old data won’t break
    this.currentLat = 0.0,
    this.currentLng = 0.0,
    this.availability = true,
  });

  factory DriverModel.fromMap(Map<String, dynamic> map, String docId) {
    return DriverModel(
      id: docId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      cnic: map['cnic'] ?? '',
      vehicleType: map['vehicleType'] ?? '',
      vehicleNumber: map['vehicleNumber'] ?? '',
      licenseNumber: map['licenseNumber'] ?? '',
      profileImage: map['profileImage'] ?? '',
      cnicImage: map['cnicImage'] ?? '',
      licenseImage: map['licenseImage'] ?? '',
      vehicleImage: map['vehicleImage'] ?? '',
      verificationStatus: map['verificationStatus'] ?? 'pending',

      // ✅ NEW fields from Firestore
      currentLat: (map['currentLat'] ?? 0).toDouble(),
      currentLng: (map['currentLng'] ?? 0).toDouble(),
      availability: map['availability'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'cnic': cnic,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'licenseNumber': licenseNumber,
      'profileImage': profileImage,
      'cnicImage': cnicImage,
      'licenseImage': licenseImage,
      'vehicleImage': vehicleImage,
      'verificationStatus': verificationStatus,

      // ✅ NEW fields
      'currentLat': currentLat,
      'currentLng': currentLng,
      'availability': availability,
    };
  }
}
