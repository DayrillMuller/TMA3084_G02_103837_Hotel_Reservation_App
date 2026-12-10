import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/hotel.dart';
import '../models/reservation.dart';

abstract class HotelRepository {
  Stream<List<Hotel>> watchHotels();
  Future<void> seedDefaultHotelsIfEmpty();
  Stream<List<Reservation>> watchReservations(String? userId);
  Future<void> addReservation(Reservation reservation);
  Future<void> deleteReservation(String id);
}

class FirestoreHotelRepository implements HotelRepository {
  FirestoreHotelRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _hotels =>
      _firestore.collection('hotels');

  CollectionReference<Map<String, dynamic>> get _reservations =>
      _firestore.collection('reservations');

  @override
  Stream<List<Hotel>> watchHotels() {
    return _hotels.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Hotel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> seedDefaultHotelsIfEmpty() async {
    final existing = await _hotels.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = _firestore.batch();
    for (final hotel in defaultHotels) {
      batch.set(_hotels.doc(hotel.id), hotel.toMap());
    }
    await batch.commit();
  }

  @override
  Stream<List<Reservation>> watchReservations(String? userId) {
    final query = (userId != null && userId.isNotEmpty)
        ? _reservations.where('userId', isEqualTo: userId)
        : _reservations;
    return query.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Reservation.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> addReservation(Reservation reservation) async {
    await _reservations.add({
      ...reservation.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteReservation(String id) async {
    await _reservations.doc(id).delete();
  }
}
