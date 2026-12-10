import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/models/reservation.dart';
import 'package:hotel_reservation_app/screens/home_shell.dart';
import 'package:hotel_reservation_app/screens/hotel_map_screen.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

final Uint8List _blankPng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

class _TestTileProvider extends TileProvider {
  @override
  ImageProvider<Object> getImage(TileCoordinates c, TileLayer o) =>
      MemoryImage(_blankPng);
}

class _InMemoryAuth implements AuthService {
  AppUser? _user;
  final _ctrl = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get authStateChanges => _ctrl.stream;

  @override
  Future<AppUser> signIn(String email, String password) async {
    _user = AppUser(uid: 'int-103837', email: email.trim());
    _ctrl.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> signUp(String email, String password) =>
      signIn(email, password);

  @override
  Future<void> signOut() async {
    _user = null;
    _ctrl.add(null);
  }
}

class _InMemoryRepo implements HotelRepository {
  final _reservations = <Reservation>[];
  final _resCtrl = StreamController<List<Reservation>>.broadcast();

  @override
  Stream<List<Hotel>> watchHotels() => Stream<List<Hotel>>.value(defaultHotels);

  @override
  Future<void> seedDefaultHotelsIfEmpty() async {}

  @override
  Stream<List<Reservation>> watchReservations(String? userId) async* {
    yield List<Reservation>.from(_reservations);
    yield* _resCtrl.stream;
  }

  @override
  Future<void> addReservation(Reservation r) async {
    _reservations.add(r);
    _resCtrl.add(List<Reservation>.from(_reservations));
  }

  @override
  Future<void> deleteReservation(String id) async {
    _reservations.removeWhere((r) => r.id == id);
    _resCtrl.add(List<Reservation>.from(_reservations));
  }
}

class _StubAi implements AiService {
  @override
  Future<String> ask(String prompt) async =>
      'Aurelia Grand Samarahan is the closest boutique hotel to FCSIT UNIMAS.';
}

class _StubLocation implements LocationService {
  @override
  Future<LocationResult> getCurrentLocation() async => const LocationResult(
        status: LocationStatus.granted,
        latitude: 1.46829,
        longitude: 110.42905,
      );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'end-to-end flow: book room, view bookings, ask AI, and locate nearest hotel on map',
      (tester) async {
    final auth = _InMemoryAuth();
    final repo = _InMemoryRepo();
    final ai = _StubAi();
    final loc = _StubLocation();
    const user = AppUser(uid: 'int-103837', email: 'dayrill1901@gmail.com');

    await tester.pumpWidget(
      HotelReservationApp(
        home: HomeShell(
          user: user,
          authService: auth,
          repository: repo,
          aiService: ai,
          mapTab: HotelMapScreen(
            repository: repo,
            locationService: loc,
            tileProvider: _TestTileProvider(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Booking Form (Lab 06 UI preserved)
    expect(find.text('Aurelia Grand Hotel'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest name'),
      'Dayrill Muller',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '0123456789',
    );
    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reserve'));
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    // 2. Choose Your Room screen opens
    expect(find.text('Choose Your Room'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Bookings tab shows Firestore hotels & newly saved reservation
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Aurelia Grand Samarahan'), findsOneWidget);
    expect(find.text('Dayrill Muller • DOUBLE'), findsOneWidget);

    // 4. AI Concierge tab answers a question
    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('ai_prompt_field')),
      'Which hotel is closest to UNIMAS?',
    );
    await tester.tap(find.byKey(const ValueKey('ai_ask_button')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('closest boutique hotel to FCSIT UNIMAS'),
      findsOneWidget,
    );

    // 5. Map tab locates user and shows Nearest hotel banner
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('btn_locate_me')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Nearest hotel: Aurelia Grand Samarahan'),
      findsOneWidget,
    );
  });
}
