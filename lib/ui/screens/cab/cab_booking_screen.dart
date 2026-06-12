import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../models/booking.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../../widgets/mock_map_view.dart';
import 'cab_tracking_screen.dart';

class CabBookingScreen extends StatefulWidget {
  const CabBookingScreen({super.key, this.showAsTab = false});

  final bool showAsTab;

  @override
  State<CabBookingScreen> createState() => _CabBookingScreenState();
}

class _CabBookingScreenState extends State<CabBookingScreen> {
  UrgencyLevel _urgency = UrgencyLevel.low;
  final _pickup = TextEditingController(text: 'Home, Block B');
  final _drop = TextEditingController(text: 'Clinic / Hospital');

  @override
  void dispose() {
    _pickup.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _confirm() {
    final pickup = _pickup.text.trim();
    final drop = _drop.text.trim();
    if (pickup.isEmpty || drop.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter pickup and drop locations.')),
      );
      return;
    }

    final booking = context.read<AppState>().createCabBooking(
          urgency: _urgency,
          pickup: pickup,
          drop: drop,
        );

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CabTrackingScreen(bookingId: booking.id)),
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
                Text(
                  'Cab service (fallback)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  'For non-critical hospital transport when ambulances are busy.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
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
                const Text('Map view (mocked)', style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                PulseMapView(
                  center: const LatLng(28.6315, 77.2167),
                  markers: {
                    const Marker(markerId: MarkerId('pickup'), position: LatLng(28.6315, 77.2167)),
                    const Marker(markerId: MarkerId('drop'), position: LatLng(28.6415, 77.2267)),
                  },
                  useGoogleMaps: app.useGoogleMaps,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _confirm,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Confirm booking'),
                ),
                const SizedBox(height: 10),
                Text(
                  'No backend: booking & tracking are mocked for demo.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: widget.showAsTab ? AppBar(title: const Text('Cab Service')) : null,
      body: SafeArea(child: content),
    );
  }
}

