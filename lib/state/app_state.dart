import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/ambulance.dart';
import '../models/booking.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _fleet = _buildMockFleet();
  }

  bool hasSeenOnboarding = false;
  bool isLoggedIn = false;
  UserProfile? user;
  bool useGoogleMaps = false;

  late List<Ambulance> _fleet;
  final List<Booking> _bookings = [];

  List<Ambulance> get fleet => List.unmodifiable(_fleet);
  List<Booking> get bookings {
    final sorted = [..._bookings]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  bool get hasAvailableAmbulance =>
      _fleet.any((a) => a.status == VehicleStatus.available);

  void completeOnboarding() {
    hasSeenOnboarding = true;
    notifyListeners();
  }

  void login({required String name, required String phone}) {
    user = UserProfile(
      name: name,
      phone: phone,
      bloodGroup: 'O+',
      allergies: 'None (mocked)',
    );
    isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    user = null;
    notifyListeners();
  }

  void setUseGoogleMaps(bool enabled) {
    useGoogleMaps = enabled;
    notifyListeners();
  }

  void setAllAmbulancesBusy(bool busy) {
    for (final a in _fleet) {
      a.status = busy ? VehicleStatus.busy : VehicleStatus.available;
    }
    notifyListeners();
  }

  void toggleAmbulanceStatus(String id) {
    final idx = _fleet.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    _fleet[idx].status =
        _fleet[idx].status == VehicleStatus.available ? VehicleStatus.busy : VehicleStatus.available;
    notifyListeners();
  }

  Booking createAmbulanceBooking({
    required AmbulanceType type,
    required UrgencyLevel urgency,
    required String pickup,
    required String drop,
  }) {
    final ambulance = _fleet.firstWhere(
      (a) => a.status == VehicleStatus.available,
      orElse: () => throw StateError('No ambulances available'),
    );
    ambulance.status = VehicleStatus.busy;

    final booking = Booking(
      id: _generateBookingId(prefix: 'AMB'),
      kind: BookingKind.ambulance,
      createdAt: DateTime.now(),
      pickup: pickup,
      drop: drop,
      urgency: urgency,
      ambulanceType: type,
      assignedAmbulanceId: ambulance.id,
      etaMinutes: _mockEtaMinutes(urgency),
      estimatedCost: _mockCost(BookingKind.ambulance, urgency),
      driverName: _mockDriverName(),
      driverPhone: _mockPhone(),
    );
    _bookings.add(booking);
    notifyListeners();
    return booking;
  }

  Booking createCabBooking({
    required UrgencyLevel urgency,
    required String pickup,
    required String drop,
  }) {
    final booking = Booking(
      id: _generateBookingId(prefix: 'CAB'),
      kind: BookingKind.cab,
      createdAt: DateTime.now(),
      pickup: pickup,
      drop: drop,
      urgency: urgency,
      etaMinutes: max(4, 10 - urgency.index * 2),
      estimatedCost: _mockCost(BookingKind.cab, urgency),
      driverName: _mockDriverName(),
      driverPhone: _mockPhone(),
    );
    _bookings.add(booking);
    notifyListeners();
    return booking;
  }

  Booking? bookingById(String id) {
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx < 0) return null;
    return _bookings[idx];
  }

  void advanceStage(String bookingId) {
    final booking = bookingById(bookingId);
    if (booking == null) return;
    if (booking.stage == TrackingStage.cancelled || booking.stage == TrackingStage.arrived) return;

    booking.stage = switch (booking.stage) {
      TrackingStage.booked => TrackingStage.dispatched,
      TrackingStage.dispatched => TrackingStage.enRoute,
      TrackingStage.enRoute => TrackingStage.arrived,
      _ => booking.stage,
    };

    notifyListeners();
  }

  void cancelBooking(String bookingId) {
    final booking = bookingById(bookingId);
    if (booking == null) return;
    booking.stage = TrackingStage.cancelled;

    if (booking.assignedAmbulanceId case final ambId?) {
      final idx = _fleet.indexWhere((a) => a.id == ambId);
      if (idx >= 0) _fleet[idx].status = VehicleStatus.available;
    }

    notifyListeners();
  }

  List<Ambulance> _buildMockFleet() {
    return [
      Ambulance(
        id: 'A-101',
        type: AmbulanceType.als,
        status: VehicleStatus.available,
        distanceKm: 1.2,
        rating: 4.8,
        equipment: const ['Ventilator', 'ECG', 'Oxygen', 'Defib'],
      ),
      Ambulance(
        id: 'A-102',
        type: AmbulanceType.bls,
        status: VehicleStatus.available,
        distanceKm: 2.4,
        rating: 4.5,
        equipment: const ['Oxygen', 'First Aid', 'Stretcher'],
      ),
      Ambulance(
        id: 'A-103',
        type: AmbulanceType.neonatal,
        status: VehicleStatus.busy,
        distanceKm: 3.1,
        rating: 4.7,
        equipment: const ['Incubator', 'Oxygen', 'Suction'],
      ),
    ];
  }

  static final _rand = Random();

  String _generateBookingId({required String prefix}) {
    final n = 100000 + _rand.nextInt(900000);
    return '$prefix-$n';
  }

  int _mockEtaMinutes(UrgencyLevel urgency) =>
      max(3, 12 - urgency.index * 3 + _rand.nextInt(3));

  double _mockCost(BookingKind kind, UrgencyLevel urgency) {
    final base = kind == BookingKind.ambulance ? 750.0 : 220.0;
    final multiplier = switch (urgency) {
      UrgencyLevel.low => 1.0,
      UrgencyLevel.medium => 1.25,
      UrgencyLevel.critical => 1.6,
    };
    return (base * multiplier) + _rand.nextInt(120);
  }

  String _mockDriverName() {
    const names = [
      'Arjun Singh',
      'Meera Nair',
      'Rahul Verma',
      'Ananya Gupta',
      'Kabir Khan',
    ];
    return names[_rand.nextInt(names.length)];
  }

  String _mockPhone() {
    final a = 7000000000 + _rand.nextInt(999999999);
    return '+91 $a';
  }
}

