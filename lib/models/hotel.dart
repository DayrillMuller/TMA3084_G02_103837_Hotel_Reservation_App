class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerNight,
    required this.roomType,
    required this.amenities,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String description;
  final int pricePerNight;
  final String roomType;
  final List<String> amenities;
  final double latitude;
  final double longitude;

  factory Hotel.fromMap(String id, Map<String, dynamic> map) {
    final rawAmenities = map['amenities'];
    return Hotel(
      id: id,
      name: (map['name'] as String?) ?? 'Unnamed Hotel',
      description: (map['description'] as String?) ?? '',
      pricePerNight: (map['pricePerNight'] as num?)?.toInt() ?? 180,
      roomType: (map['roomType'] as String?) ?? 'Double Room',
      amenities: rawAmenities is List
          ? rawAmenities.map((e) => e.toString()).toList()
          : const <String>[],
      latitude: (map['latitude'] as num?)?.toDouble() ?? 1.46829,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 110.42905,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'pricePerNight': pricePerNight,
      'roomType': roomType,
      'amenities': amenities,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

const List<Hotel> defaultHotels = [
  Hotel(
    id: 'aurelia-grand-samarahan',
    name: 'Aurelia Grand Samarahan',
    description: 'Boutique lakeside suites 200 m from FCSIT, UNIMAS.',
    pricePerNight: 180,
    roomType: 'Double Room',
    amenities: ['Free Wi-Fi', 'Queen Bed', 'Smart TV'],
    latitude: 1.46710,
    longitude: 110.42810,
  ),
  Hotel(
    id: 'unimas-lakeview-lodge',
    name: 'UNIMAS Lakeview Lodge',
    description: 'Spacious family suites overlooking Lake UNIMAS.',
    pricePerNight: 260,
    roomType: 'Family Room',
    amenities: ['Free Wi-Fi', '2 Beds', 'Living Lounge'],
    latitude: 1.46480,
    longitude: 110.42520,
  ),
  Hotel(
    id: 'samarahan-riverside-inn',
    name: 'Samarahan Riverside Inn',
    description: 'Modern business single rooms near Summer Mall.',
    pricePerNight: 120,
    roomType: 'Single Room',
    amenities: ['Free Wi-Fi', 'City View', 'Work Desk'],
    latitude: 1.45620,
    longitude: 110.45790,
  ),
  Hotel(
    id: 'kuching-waterfront-grand',
    name: 'Kuching Waterfront Suites',
    description: 'Heritage luxury hotel along the Sarawak River esplanade.',
    pricePerNight: 240,
    roomType: 'Double Room',
    amenities: ['River View', 'Infinity Pool', 'Breakfast'],
    latitude: 1.55940,
    longitude: 110.34580,
  ),
];
