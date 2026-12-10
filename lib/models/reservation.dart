class Reservation {
  const Reservation({
    required this.id,
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.roomType,
    required this.includeBreakfast,
    required this.estimatedTotal,
    required this.userId,
    required this.userEmail,
  });

  final String id;
  final String guestName;
  final String phone;
  final String checkIn;
  final int guests;
  final String roomType;
  final bool includeBreakfast;
  final int estimatedTotal;
  final String userId;
  final String userEmail;

  factory Reservation.fromMap(String id, Map<String, dynamic> map) {
    return Reservation(
      id: id,
      guestName: (map['guestName'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      checkIn: (map['checkIn'] as String?) ?? '',
      guests: (map['guests'] as num?)?.toInt() ?? 1,
      roomType: (map['roomType'] as String?) ?? 'double',
      includeBreakfast: (map['includeBreakfast'] as bool?) ?? false,
      estimatedTotal: (map['estimatedTotal'] as num?)?.toInt() ?? 180,
      userId: (map['userId'] as String?) ?? '',
      userEmail: (map['userEmail'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'guestName': guestName,
      'phone': phone,
      'checkIn': checkIn,
      'guests': guests,
      'roomType': roomType,
      'includeBreakfast': includeBreakfast,
      'estimatedTotal': estimatedTotal,
      'userId': userId,
      'userEmail': userEmail,
    };
  }
}
