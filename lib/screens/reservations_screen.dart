import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/hotel.dart';
import '../models/reservation.dart';
import '../services/hotel_repository.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({
    super.key,
    required this.repository,
    this.userId,
    this.userEmail,
  });

  final HotelRepository repository;
  final String? userId;
  final String? userEmail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.cloud_done_outlined,
              color: HotelReservationApp.goldAccent,
            ),
            SizedBox(width: 10),
            Text('Hotels & Bookings'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Seed sample hotels to Firestore',
            icon: const Icon(Icons.cloud_upload_outlined),
            onPressed: () async {
              await repository.seedDefaultHotelsIfEmpty();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Firestore hotels collection synced.'),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (userEmail != null && userEmail!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Signed in as $userEmail',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: HotelReservationApp.navyPrimary,
                  ),
                ),
              ),
            const Text(
              'Firestore Hotels',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: HotelReservationApp.navyPrimary,
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Hotel>>(
              stream: repository.watchHotels(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text('Error loading hotels: ${snapshot.error}'),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final hotels = snapshot.data ?? const <Hotel>[];
                if (hotels.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('No hotels in Firestore yet.'),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: repository.seedDefaultHotelsIfEmpty,
                            icon: const Icon(Icons.add_business_outlined),
                            label: const Text('Seed Sample Hotels'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(
                  children: hotels
                      .map(
                        (hotel) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: HotelReservationApp.goldAccent
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.apartment_rounded,
                                color: HotelReservationApp.navyPrimary,
                              ),
                            ),
                            title: Text(
                              hotel.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: HotelReservationApp.navyPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${hotel.description}\nLat ${hotel.latitude.toStringAsFixed(5)}, Lng ${hotel.longitude.toStringAsFixed(5)}',
                            ),
                            isThreeLine: true,
                            trailing: Text(
                              'RM ${hotel.pricePerNight}',
                              style: const TextStyle(
                                color: HotelReservationApp.goldAccent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'My Reservations',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: HotelReservationApp.navyPrimary,
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Reservation>>(
              stream: repository.watchReservations(userId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child:
                          Text('Error loading reservations: ${snapshot.error}'),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final reservations = snapshot.data ?? const <Reservation>[];
                if (reservations.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No reservations yet. Submit the Book a Room form to save one to Firestore.',
                      ),
                    ),
                  );
                }
                return Column(
                  children: reservations
                      .map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const Icon(
                              Icons.bookmark_added_rounded,
                              color: HotelReservationApp.navyPrimary,
                            ),
                            title: Text(
                              '${item.guestName} • ${item.roomType.toUpperCase()}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              'Check-in ${item.checkIn} • ${item.guests} guests • RM ${item.estimatedTotal}/night',
                            ),
                            trailing: IconButton(
                              tooltip: 'Cancel reservation',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  repository.deleteReservation(item.id),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
