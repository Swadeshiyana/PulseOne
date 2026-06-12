import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../models/ambulance.dart';
import '../../../models/booking.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../../widgets/mock_map_view.dart';
import '../cab/cab_booking_screen.dart';
import 'ambulance_fleet_screen.dart';
import 'ambulance_tracking_screen.dart';

class AmbulanceBookingScreen extends StatefulWidget {
  const AmbulanceBookingScreen({super.key, this.showAsTab = false});

  final bool showAsTab;

  @override
  State<AmbulanceBookingScreen> createState() => _AmbulanceBookingScreenState();
}

class _AmbulanceBookingScreenState extends State<AmbulanceBookingScreen> {
  AmbulanceType _type = AmbulanceType.bls;
  UrgencyLevel _urgency = UrgencyLevel.medium;
  final _pickup = TextEditingController(text: 'School Gate, Sector 12');
  final _drop = TextEditingController(text: 'City General Hospital');

  @override
  void dispose() {
    _pickup.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _confirm() {
    final app = context.read<AppState>();
    final pickup = _pickup.text.trim();
    final drop = _drop.text.trim();
    if (pickup.isEmpty || drop.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter pickup and drop locations.')),
      );
      return;
    }

    if (!app.hasAvailableAmbulance) {
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No ambulances available',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                'For non-critical transport, you can book a cab as a fallback.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CabBookingScreen()),
                  );
                },
                icon: const Icon(Icons.local_taxi),
                label: const Text('Book Cab Instead'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      );
      return;
    }

    final booking = app.createAmbulanceBooking(
      type: _type,
      urgency: _urgency,
      pickup: pickup,
      drop: drop,
    );

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AmbulanceTrackingScreen(bookingId: booking.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    final content = ListView(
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
                      'Ambulance booking',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AmbulanceFleetScreen()),
                        );
                      },
                      icon: const Icon(Icons.directions_bus_filled_outlined),
                      label: const Text('Fleet'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AmbulanceType>(
                  value: _type,
                  items: AmbulanceType.values
                      .map((t) => DropdownMenuItem(value: t, child: Text(ambulanceTypeLabel(t))))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v ?? _type),
                  decoration: const InputDecoration(
                    labelText: 'Ambulance type',
                    prefixIcon: Icon(Icons.emergency),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UrgencyLevel>(
                  value: _urgency,
                  items: UrgencyLevel.values
                      .map((u) => DropdownMenuItem(value: u, child: Text(urgencyLabel(u))))
                      .toList(),
                  onChanged: (v) => setState(() => _urgency = v ?? _urgency),
                  decoration: const InputDecoration(
                    labelText: 'Urgency level',
                    prefixIcon: Icon(Icons.warning_amber),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pickup,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Pickup location',
                    prefixIcon: Icon(Icons.my_location),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _drop,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Drop location',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Map view (mocked)',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                PulseMapView(
                  center: const LatLng(28.6139, 77.2090),
                  markers: {
                    const Marker(markerId: MarkerId('pickup'), position: LatLng(28.6139, 77.2090)),
                    const Marker(markerId: MarkerId('drop'), position: LatLng(28.6239, 77.2190)),
                  },
                  useGoogleMaps: app.useGoogleMaps,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _confirm,
                  icon: const Icon(Icons.check_circle),
                  label: Text(app.hasAvailableAmbulance ? 'Confirm booking' : 'No ambulances available'),
                ),
                const SizedBox(height: 10),
                Text(
                  'No backend: all data & tracking are mocked for demo.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: widget.showAsTab ? AppBar(title: const Text('Book Ambulance')) : null,
      body: SafeArea(child: content),
    );
  }
}

