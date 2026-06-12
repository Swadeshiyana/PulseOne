import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/ambulance.dart';
import '../../../models/booking.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../book/ambulance_tracking_screen.dart';
import '../cab/cab_tracking_screen.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final booking = app.bookingById(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking')),
        body: const Center(child: Text('Booking not found (mock).')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmation'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          booking.id,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const Spacer(),
                        _StageChip(stage: booking.stage),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _RowKV(label: 'Service', value: booking.kind == BookingKind.ambulance ? 'Ambulance' : 'Cab'),
                    if (booking.ambulanceType case final t?)
                      _RowKV(label: 'Ambulance type', value: ambulanceTypeLabel(t)),
                    _RowKV(label: 'Urgency', value: urgencyLabel(booking.urgency)),
                    _RowKV(label: 'ETA', value: '${booking.etaMinutes} min'),
                    _RowKV(label: 'Estimated cost', value: '₹${booking.estimatedCost.toStringAsFixed(0)}'),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Text(
                      'Route',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _RouteTile(label: 'Pickup', value: booking.pickup),
                    const SizedBox(height: 8),
                    _RouteTile(label: 'Drop', value: booking.drop),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Driver (mocked)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    _RowKV(label: 'Name', value: booking.driverName),
                    _RowKV(label: 'Contact', value: booking.driverPhone),
                    if (booking.assignedAmbulanceId case final ambId?)
                      _RowKV(label: 'Vehicle ID', value: ambId),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: booking.stage == TrackingStage.cancelled
                  ? null
                  : () {
                      final Widget next = booking.kind == BookingKind.ambulance
                          ? AmbulanceTrackingScreen(bookingId: booking.id)
                          : CabTrackingScreen(bookingId: booking.id);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => next),
                      );
                    },
              icon: const Icon(Icons.my_location),
              label: const Text('Open Tracking'),
            ),
            const SizedBox(height: 10),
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
                    label: const Text('Call driver'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (booking.stage == TrackingStage.arrived || booking.stage == TrackingStage.cancelled)
                        ? null
                        : () {
                            app.cancelBooking(booking.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Booking cancelled (mock).')),
                            );
                          },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({required this.stage});

  final TrackingStage stage;

  @override
  Widget build(BuildContext context) {
    final color = switch (stage) {
      TrackingStage.cancelled => AppColors.emergencyRed,
      TrackingStage.arrived => AppColors.healthGreen,
      _ => AppColors.ambulanceBlue,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        trackingStageLabel(stage),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _RowKV extends StatelessWidget {
  const _RowKV({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _RouteTile extends StatelessWidget {
  const _RouteTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGreyBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

