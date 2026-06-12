import 'ambulance.dart';

enum BookingKind { ambulance, cab }

enum UrgencyLevel { low, medium, critical }

String urgencyLabel(UrgencyLevel level) => switch (level) {
      UrgencyLevel.low => 'Low',
      UrgencyLevel.medium => 'Medium',
      UrgencyLevel.critical => 'Critical',
    };

enum TrackingStage { booked, dispatched, enRoute, arrived, cancelled }

String trackingStageLabel(TrackingStage stage) => switch (stage) {
      TrackingStage.booked => 'Booked',
      TrackingStage.dispatched => 'Dispatched',
      TrackingStage.enRoute => 'En Route',
      TrackingStage.arrived => 'Arrived',
      TrackingStage.cancelled => 'Cancelled',
    };

class Booking {
  Booking({
    required this.id,
    required this.kind,
    required this.createdAt,
    required this.pickup,
    required this.drop,
    required this.urgency,
    required this.estimatedCost,
    required this.etaMinutes,
    required this.driverName,
    required this.driverPhone,
    this.ambulanceType,
    this.assignedAmbulanceId,
    this.stage = TrackingStage.booked,
  });

  final String id;
  final BookingKind kind;
  final DateTime createdAt;

  final String pickup;
  final String drop;
  final UrgencyLevel urgency;

  final int etaMinutes;
  final double estimatedCost;

  final String driverName;
  final String driverPhone;

  final AmbulanceType? ambulanceType;
  final String? assignedAmbulanceId;

  TrackingStage stage;
}

class UserProfile {
  UserProfile({
    required this.name,
    required this.phone,
    required this.bloodGroup,
    required this.allergies,
  });

  final String name;
  final String phone;
  final String bloodGroup;
  final String allergies;
}

