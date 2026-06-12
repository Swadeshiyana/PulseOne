import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

class DriverLocationService {
  StreamSubscription<Position>? _sub;

  Future<void> startTracking(String uid) async {
    // Check permission
    LocationPermission perm =
    await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return;
    }
    if (perm == LocationPermission.deniedForever) {
      return;
    }

    // Stream location updates every 5 seconds
    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // metres
      ),
    ).listen(
          (Position pos) async {
        try {
          await FirebaseFirestore.instance
              .collection('drivers')
              .doc(uid)
              .update({
            'currentLat':        pos.latitude,
            'currentLng':        pos.longitude,
            'lastLocationUpdate':
            FieldValue.serverTimestamp(),
          });
          debugPrint(
              '=== LOCATION UPDATE: '
                  '${pos.latitude}, ${pos.longitude} ===');
        } catch (e) {
          debugPrint(
              '=== LOCATION UPDATE ERROR: $e ===');
        }
      },
      onError: (e) =>
          debugPrint('=== GPS ERROR: $e ==='),
    );
  }

  void stopTracking() {
    _sub?.cancel();
    _sub = null;
    debugPrint('=== LOCATION TRACKING STOPPED ===');
  }

  bool get isTracking => _sub != null;
}