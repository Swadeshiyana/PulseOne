import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/booking.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../../widgets/pulse_logo.dart';
import '../common/booking_confirmation_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final bookings = app.bookings;

    return Scaffold(
      appBar: AppBar(
        title: const PulseLogo(size: 38),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              app.logout();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logged out (mock).')));
            },
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 6),
        ],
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
                    Text(
                      user?.name ?? 'Guest',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.phone ?? '-',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    Text(
                      'Medical details (mock)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _RowKV(label: 'Blood group', value: user?.bloodGroup ?? '—'),
                    _RowKV(label: 'Allergies', value: user?.allergies ?? '—'),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Google Maps view',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Enable real maps (requires API key).',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: app.useGoogleMaps,
                          onChanged: (v) => app.setUseGoogleMaps(v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Booking history',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            if (bookings.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No bookings yet.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...bookings.map(
                (b) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    tileColor: AppColors.medicalWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.cardBorder),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: (b.kind == BookingKind.ambulance
                              ? AppColors.emergencyRed
                              : AppColors.ambulanceBlue)
                          .withOpacity(0.12),
                      child: Icon(
                        b.kind == BookingKind.ambulance ? Icons.emergency : Icons.local_taxi,
                        color: b.kind == BookingKind.ambulance ? AppColors.emergencyRed : AppColors.ambulanceBlue,
                      ),
                    ),
                    title: Text(b.id, style: const TextStyle(fontWeight: FontWeight.w900)),
                    subtitle: Text('${b.pickup} → ${b.drop}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => BookingConfirmationScreen(bookingId: b.id)),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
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

