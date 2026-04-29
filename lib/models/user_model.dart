class AppUser {
  final String id;
  final String email;
  final String role; // 'resident' or 'admin'
  final String fullName;
  final String apartmentNumber;
  final String? entrance; // Подъезд
  final String? houseId;
  final String? fcmToken;

  AppUser({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    required this.apartmentNumber,
    this.entrance,
    this.houseId,
    this.fcmToken,
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String documentId) {
    return AppUser(
      id: documentId,
      email: data['email'] ?? '',
      role: data['role'] ?? 'resident',
      fullName: data['fullName'] ?? '',
      apartmentNumber: data['apartmentNumber'] ?? '',
      entrance: data['entrance'],
      houseId: data['houseId'],
      fcmToken: data['fcmToken'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'fullName': fullName,
      'apartmentNumber': apartmentNumber,
      if (entrance != null) 'entrance': entrance,
      if (houseId != null) 'houseId': houseId,
      if (fcmToken != null) 'fcmToken': fcmToken,
    };
  }
}
