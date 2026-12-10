import 'dart:async';
import 'dart:typed_data';

import 'package:free_map/free_map.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/models/reservation.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:hotel_reservation_app/services/location_service.dart';

/// 1x1 transparent PNG bytes so FlutterMap renders cleanly in offline widget tests.
final Uint8List kTransparentPng = Uint8List.fromList(const <int>[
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

class FakeTileProvider extends TileProvider {
  @override
  ImageProvider<Object> getImage(
    TileCoordinates coordinates,
    TileLayer options,
  ) {
    return MemoryImage(kTransparentPng);
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? initialUser, this.error})
      : _currentUser = initialUser;

  AppUser? _currentUser;
  final Object? error;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser> signIn(String email, String password) async {
    if (error != null) throw error!;
    _currentUser = AppUser(uid: 'uid-103837', email: email.trim());
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> signUp(String email, String password) async {
    if (error != null) throw error!;
    _currentUser = AppUser(uid: 'uid-new-103837', email: email.trim());
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() => _controller.close();
}

class FakeHotelRepository implements HotelRepository {
  FakeHotelRepository({
    List<Hotel>? initialHotels,
    List<Reservation>? initialReservations,
  })  : _hotels = List<Hotel>.from(initialHotels ?? defaultHotels),
        _reservations = List<Reservation>.from(initialReservations ?? const []);

  final List<Hotel> _hotels;
  final List<Reservation> _reservations;
  final _hotelsController = StreamController<List<Hotel>>.broadcast();
  final _reservationsController =
      StreamController<List<Reservation>>.broadcast();

  List<Hotel> get hotels => List.unmodifiable(_hotels);
  List<Reservation> get reservations => List.unmodifiable(_reservations);

  @override
  Stream<List<Hotel>> watchHotels() async* {
    yield List<Hotel>.from(_hotels);
    yield* _hotelsController.stream;
  }

  @override
  Future<void> seedDefaultHotelsIfEmpty() async {
    if (_hotels.isEmpty) {
      _hotels.addAll(defaultHotels);
      _hotelsController.add(List<Hotel>.from(_hotels));
    }
  }

  @override
  Stream<List<Reservation>> watchReservations(String? userId) async* {
    List<Reservation> filter(List<Reservation> list) {
      if (userId == null || userId.isEmpty) return list;
      return list.where((r) => r.userId == userId).toList();
    }

    yield filter(_reservations);
    await for (final list in _reservationsController.stream) {
      yield filter(list);
    }
  }

  @override
  Future<void> addReservation(Reservation reservation) async {
    final created = Reservation(
      id: 'res-${_reservations.length + 1}',
      guestName: reservation.guestName,
      phone: reservation.phone,
      checkIn: reservation.checkIn,
      guests: reservation.guests,
      roomType: reservation.roomType,
      includeBreakfast: reservation.includeBreakfast,
      estimatedTotal: reservation.estimatedTotal,
      userId: reservation.userId,
      userEmail: reservation.userEmail,
    );
    _reservations.add(created);
    _reservationsController.add(List<Reservation>.from(_reservations));
  }

  @override
  Future<void> deleteReservation(String id) async {
    _reservations.removeWhere((r) => r.id == id);
    _reservationsController.add(List<Reservation>.from(_reservations));
  }

  void dispose() {
    _hotelsController.close();
    _reservationsController.close();
  }
}

class FakeAiService implements AiService {
  FakeAiService({this.answer = '', this.error, this.failCount = 0});

  final String answer;
  final Object? error;
  final int failCount;
  int calls = 0;

  @override
  Future<String> ask(String prompt) async {
    calls++;
    if (error != null && (failCount == 0 || calls <= failCount)) {
      throw error!;
    }
    return answer;
  }
}

class FakeLocationService implements LocationService {
  FakeLocationService(this.result);

  LocationResult result;

  @override
  Future<LocationResult> getCurrentLocation() async => result;
}
