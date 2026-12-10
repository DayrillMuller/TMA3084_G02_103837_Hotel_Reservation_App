import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/reservation.dart';
import 'package:hotel_reservation_app/screens/reservations_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  testWidgets('displays Firestore hotels with latitude and longitude',
      (tester) async {
    final repo = FakeHotelRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReservationsScreen(
          repository: repo,
          userId: 'uid-103837',
          userEmail: 'dayrill1901@gmail.com',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Signed in as dayrill1901@gmail.com'), findsOneWidget);
    expect(find.text('Aurelia Grand Samarahan'), findsOneWidget);
    expect(find.textContaining('Lat 1.46710, Lng 110.42810'), findsOneWidget);
  });

  testWidgets('seeds sample hotels when Firestore hotels collection is empty',
      (tester) async {
    final repo = FakeHotelRepository(initialHotels: const []);
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ReservationsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();

    expect(find.text('No hotels in Firestore yet.'), findsOneWidget);
    await tester.tap(find.text('Seed Sample Hotels'));
    await tester.pumpAndSettle();

    expect(find.text('Aurelia Grand Samarahan'), findsOneWidget);
  });

  testWidgets('displays saved reservations and deletes on tap', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = FakeHotelRepository(
      initialReservations: const [
        Reservation(
          id: 'res-1',
          guestName: 'Dayrill Muller',
          phone: '0123456789',
          checkIn: '10/12/2026',
          guests: 2,
          roomType: 'double',
          includeBreakfast: true,
          estimatedTotal: 230,
          userId: 'uid-103837',
          userEmail: 'dayrill1901@gmail.com',
        ),
      ],
    );
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReservationsScreen(
          repository: repo,
          userId: 'uid-103837',
          userEmail: 'dayrill1901@gmail.com',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dayrill Muller • DOUBLE'), findsOneWidget);
    await tester.tap(find.byTooltip('Cancel reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Dayrill Muller • DOUBLE'), findsNothing);
    expect(find.textContaining('No reservations yet.'), findsOneWidget);
  });
}
