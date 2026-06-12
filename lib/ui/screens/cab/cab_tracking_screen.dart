import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../models/booking.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../../widgets/mock_map_view.dart';
import '../../widgets/tracking_stepper.dart';
import '../common/booking_confirmation_screen.dart';

class CabTrackingScreen extends StatefulWidget {
  const CabTrackingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  State<CabTrackingScreen> createState() => _CabTrackingScreenState();
}

class _CabTrackingScreenState extends State<CabTrackingScreen> {
  Timer? _timer;

  static const _pickup = LatLng(28.6315, 77.2167);
  static const _drop = LatLng(28.6415, 77.2267);

  LatLng _vehicle = const LatLng(28.6282, 77.2123);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    final app = context.read<AppState>();
    final booking = app.bookingById(widget.bookingId);
    if (booking == null) return;
    if (booking.stage == TrackingStage.cancelled || booking.stage == TrackingStage.arrived) {
      _timer?.cancel();
      return;
    }

    app.advanceStage(widget.bookingId);
    _moveVehicle(booking.stage);
  }

  void _moveVehicle(TrackingStage stage) {
    final t = switch (stage) {
      TrackingStage.booked => 0.20,
      TrackingStage.dispatched => 0.45,
      TrackingStage.enRoute => 0.75,
      TrackingStage.arrived => 1.0,
      TrackingStage.cancelled => 0.0,
    };

    setState(() {
      _vehicle = LatLng(
        _pickup.latitude + (_drop.latitude - _pickup.latitude) * t,
        _pickup.longitude + (_drop.longitude - _pickup.longitude) * t,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final booking = app.bookingById(widget.bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tracking')),
        body: const Center(child: Text('Booking not found (mock).')),
      );
    }

    final markers = <Marker>{
      const Marker(markerId: MarkerId('pickup'), position: _pickup),
      const Marker(markerId: MarkerId('drop'), position: _drop),
      Marker(
        markerId: const MarkerId('cab'),
        position: _vehicle,
        infoWindow: const InfoWindow(title: 'Cab (mock)'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cab Tracking'),
        actions: [
          IconButton(
            tooltip: 'Booking details',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => BookingConfirmationScreen(bookingId: booking.id)),
              );
            },
            icon: const Icon(Icons.receipt_long),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PulseMapView(center: _pickup, markers: markers, useGoogleMaps: app.useGoogleMaps),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'ETA',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const Spacer(),
                        Text(
                          '${booking.etaMinutes} min',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: AppColors.ambulanceBlue,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Driver: ${booking.driverName} • ${booking.driverPhone}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 14),
                    TrackingStepper(stage: booking.stage),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: booking.stage == TrackingStage.cancelled
                                ? null
                                : () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Calling driver (mock)…')),
                                    );
                                  },
                            icon: const Icon(Icons.call),
                            label: const Text('Call'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: (booking.stage == TrackingStage.arrived || booking.stage == TrackingStage.cancelled)
                                ? null
                                : () => app.cancelBooking(booking.id),
                            icon: const Icon(Icons.cancel),
                            label: const Text('Cancel'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

