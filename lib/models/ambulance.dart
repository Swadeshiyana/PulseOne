enum AmbulanceType { bls, als, neonatal }

String ambulanceTypeLabel(AmbulanceType type) => switch (type) {
      AmbulanceType.bls => 'Basic Life Support',
      AmbulanceType.als => 'Advanced Life Support',
      AmbulanceType.neonatal => 'Neonatal',
    };

enum VehicleStatus { available, busy }

String vehicleStatusLabel(VehicleStatus status) => switch (status) {
      VehicleStatus.available => 'Available',
      VehicleStatus.busy => 'Busy',
    };

class Ambulance {
  Ambulance({
    required this.id,
    required this.type,
    required this.status,
    required this.distanceKm,
    required this.rating,
    required this.equipment,
  });

  final String id;
  final AmbulanceType type;
  VehicleStatus status;

  final double distanceKm;
  final double rating;
  final List<String> equipment;
}

