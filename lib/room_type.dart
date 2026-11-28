import 'package:material_ui/material_ui.dart';

enum RoomPreference { single, double, family }

class RoomType {
  RoomType({
    required this.preference,
    required this.name,
    required this.icon,
    required this.pricePerNight,
    required this.description,
    required this.amenities,
    this.isExpanded = false,
  });

  final RoomPreference preference;
  final String name;
  final IconData icon;
  final int pricePerNight;
  final String description;
  final List<String> amenities;
  bool isExpanded;
}

int roomBaseRate(RoomPreference preference) {
  switch (preference) {
    case RoomPreference.single:
      return 120;
    case RoomPreference.double:
      return 180;
    case RoomPreference.family:
      return 260;
  }
}

List<RoomType> buildRooms(RoomPreference preferred) {
  return [
    RoomType(
      preference: RoomPreference.single,
      name: 'Single Room',
      icon: Icons.single_bed,
      pricePerNight: 120,
      description: 'One guest, one single bed, city view. RM 120 per night.',
      amenities: const ['Free Wi-Fi', 'City View', 'Work Desk'],
      isExpanded: preferred == RoomPreference.single,
    ),
    RoomType(
      preference: RoomPreference.double,
      name: 'Double Room',
      icon: Icons.bed,
      pricePerNight: 180,
      description: 'Two guests, one double bed. RM 180 per night.',
      amenities: const ['Free Wi-Fi', 'Queen Bed', 'Smart TV'],
      isExpanded: preferred == RoomPreference.double,
    ),
    RoomType(
      preference: RoomPreference.family,
      name: 'Family Room',
      icon: Icons.family_restroom,
      pricePerNight: 260,
      description: 'Four guests, two beds, living area. RM 260 per night.',
      amenities: const ['Free Wi-Fi', '2 Beds', 'Living Lounge'],
      isExpanded: preferred == RoomPreference.family,
    ),
  ];
}
