import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/ambulance.dart';
import '../../../state/app_state.dart';
import '../../theme/pulse_theme.dart';
import '../../widgets/status_badge.dart';

class AmbulanceFleetScreen extends StatelessWidget {
  const AmbulanceFleetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final fleet = app.fleet;
    final allBusy = fleet.every((a) => a.status == VehicleStatus.busy);

    return Scaffold(
      appBar: AppBar(title: const Text('Ambulance Fleet')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Demo toggle',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Simulate “no ambulances available” to trigger cab fallback.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Switch(
                      value: allBusy,
                      onChanged: (v) => app.setAllAmbulancesBusy(v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...fleet.map((a) => _AmbulanceCard(ambulance: a)),
          ],
        ),
      ),
    );
  }
}

class _AmbulanceCard extends StatelessWidget {
  const _AmbulanceCard({required this.ambulance});

  final Ambulance ambulance;

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final isAvailable = ambulance.status == VehicleStatus.available;
    final badgeColor = isAvailable ? AppColors.healthGreen : AppColors.emergencyRed;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    ambulance.id,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  StatusBadge(label: vehicleStatusLabel(ambulance.status), color: badgeColor),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ambulanceTypeLabel(ambulance.type),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Pill(icon: Icons.social_distance, text: '${ambulance.distanceKm.toStringAsFixed(1)} km'),
                  _Pill(icon: Icons.star, text: ambulance.rating.toStringAsFixed(1)),
                  _Pill(icon: Icons.medical_services, text: '${ambulance.equipment.length} equipment'),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Equipment: ${ambulance.equipment.join(', ')}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => app.toggleAmbulanceStatus(ambulance.id),
                      child: Text(isAvailable ? 'Mark Busy' : 'Mark Available'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightGreyBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

