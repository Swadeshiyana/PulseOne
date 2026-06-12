import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/booking.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../../widgets/action_card.dart';
import '../../widgets/pulse_logo.dart';
import '../../widgets/sos_button.dart';
import '../book/ambulance_booking_screen.dart';
import '../book/ambulance_fleet_screen.dart';
import '../cab/cab_booking_screen.dart';
import '../common/nearby_hospitals_screen.dart';
import '../common/booking_confirmation_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final recent = app.bookings.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const PulseLogo(size: 38),
        actions: [
          IconButton(
            tooltip: 'Fleet',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AmbulanceFleetScreen()),
              );
            },
            icon: const Icon(Icons.directions_bus_filled_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SosButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('SOS triggered (mock). In real app, this would call emergency services.'),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _SectionHeader(
              title: 'Quick actions',
              trailing: Text(
                app.hasAvailableAmbulance ? 'Ambulances available' : 'No ambulances available',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: app.hasAvailableAmbulance ? AppColors.healthGreen : AppColors.emergencyRed,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 10),
            ActionCard(
              icon: Icons.emergency,
              title: 'Book Ambulance',
              subtitle: 'BLS / ALS / Neonatal — mocked flow',
              color: AppColors.emergencyRed,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AmbulanceBookingScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            ActionCard(
              icon: Icons.local_taxi,
              title: 'Cab Service',
              subtitle: 'Fallback for non-critical transport',
              color: AppColors.ambulanceBlue,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CabBookingScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            ActionCard(
              icon: Icons.local_hospital,
              title: 'Nearby Hospitals',
              subtitle: 'Mocked list view',
              color: AppColors.healthGreen,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NearbyHospitalsScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
            _MockBanner(),
            const SizedBox(height: 18),
            _SectionHeader(title: 'Recent bookings', trailing: Text('${app.bookings.length} total')),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No bookings yet. Try booking an ambulance to see the full workflow.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...recent.map((b) => _BookingTile(booking: b)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const Spacer(),
        trailing,
      ],
    );
  }
}

class _MockBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.healthGreen.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.favorite, color: AppColors.healthGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Health tip (mock)',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Keep emergency contacts updated and know your blood group.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final subtitle =
        '${booking.pickup} → ${booking.drop} • ${urgencyLabel(booking.urgency)} • ${trackingStageLabel(booking.stage)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => BookingConfirmationScreen(bookingId: booking.id)),
          );
        },
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.medicalWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (booking.kind == BookingKind.ambulance ? AppColors.emergencyRed : AppColors.ambulanceBlue)
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    booking.kind == BookingKind.ambulance ? Icons.emergency : Icons.local_taxi,
                    color: booking.kind == BookingKind.ambulance ? AppColors.emergencyRed : AppColors.ambulanceBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.id,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

