import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/models/reservation.dart';
import 'package:hotel_reservation_app/room_type.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:hotel_reservation_app/services/with_backoff.dart';

void main() {
  group('Hotel model', () {
    test('toMap and fromMap round-trip latitude and longitude accurately', () {
      final original = defaultHotels.first;
      final restored = Hotel.fromMap(original.id, original.toMap());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.pricePerNight, original.pricePerNight);
      expect(restored.latitude, closeTo(original.latitude, 0.00001));
      expect(restored.longitude, closeTo(original.longitude, 0.00001));
      expect(restored.amenities, original.amenities);
    });

    test('fromMap applies sensible defaults for missing fields', () {
      final hotel = Hotel.fromMap('h-empty', const <String, dynamic>{});
      expect(hotel.name, 'Unnamed Hotel');
      expect(hotel.pricePerNight, 180);
      expect(hotel.amenities, isEmpty);
    });
  });

  group('Reservation model', () {
    test('toMap and fromMap round-trip reservation fields', () {
      const res = Reservation(
        id: 'r1',
        guestName: 'Ali Hassan',
        phone: '0123456789',
        checkIn: '10/12/2026',
        guests: 2,
        roomType: 'double',
        includeBreakfast: true,
        estimatedTotal: 230,
        userId: 'uid-1',
        userEmail: 'dayrill1901@gmail.com',
      );
      final restored = Reservation.fromMap('r1', res.toMap());
      expect(restored.guestName, 'Ali Hassan');
      expect(restored.phone, '0123456789');
      expect(restored.includeBreakfast, isTrue);
      expect(restored.estimatedTotal, 230);
      expect(restored.userEmail, 'dayrill1901@gmail.com');
    });
  });

  group('Room base rates', () {
    test('returns expected rates for single, double, and family rooms', () {
      expect(roomBaseRate(RoomPreference.single), 120);
      expect(roomBaseRate(RoomPreference.double), 180);
      expect(roomBaseRate(RoomPreference.family), 260);
    });
  });

  group('Location distance & nearest hotel', () {
    test('haversineDistanceKm returns 0 for identical coordinates', () {
      expect(haversineDistanceKm(1.46829, 110.42905, 1.46829, 110.42905), 0.0);
    });

    test('findNearestHotel returns null when hotel list is empty', () {
      expect(findNearestHotel(1.46829, 110.42905, const []), isNull);
    });

    test('findNearestHotel picks Aurelia Grand Samarahan from FCSIT UNIMAS', () {
      final nearest = findNearestHotel(1.46829, 110.42905, defaultHotels);
      expect(nearest, isNotNull);
      expect(nearest!.hotel.name, 'Aurelia Grand Samarahan');
      expect(nearest.distanceKm, lessThan(0.5));
    });

    test('findNearestHotel picks Kuching Waterfront Suites from Kuching city', () {
      final nearest = findNearestHotel(1.55900, 110.34600, defaultHotels);
      expect(nearest, isNotNull);
      expect(nearest!.hotel.name, 'Kuching Waterfront Suites');
      expect(nearest.distanceKm, lessThan(0.5));
    });

    test('LocationResult.isGranted reflects status and coordinates', () {
      const granted = LocationResult(
        status: LocationStatus.granted,
        latitude: 1.46829,
        longitude: 110.42905,
      );
      const denied = LocationResult(status: LocationStatus.denied);
      expect(granted.isGranted, isTrue);
      expect(denied.isGranted, isFalse);
    });
  });

  group('Exceptions & withBackoff', () {
    test('AiException, RateLimitException, and AuthException format message', () {
      expect(AiException('Timed out.').toString(), 'Timed out.');
      expect(
        RateLimitException().toString(),
        'Too many requests. Wait and try again.',
      );
      expect(AuthException('Invalid').toString(), 'Invalid');
    });

    test('withBackoff retries on RateLimitException and succeeds', () async {
      var attempts = 0;
      final value = await withBackoff(
        () async {
          attempts++;
          if (attempts < 2) throw RateLimitException();
          return 'ok';
        },
        retries: 2,
        initialDelay: const Duration(milliseconds: 1),
      );
      expect(value, 'ok');
      expect(attempts, 2);
    });

    test('withBackoff rethrows after exhausting retries', () async {
      await expectLater(
        withBackoff(
          () async => throw RateLimitException(),
          retries: 1,
          initialDelay: const Duration(milliseconds: 1),
        ),
        throwsA(isA<RateLimitException>()),
      );
    });
  });
}
