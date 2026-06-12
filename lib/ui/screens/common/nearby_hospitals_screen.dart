import 'package:flutter/material.dart';

import '../../theme/pulse_theme.dart';

class NearbyHospitalsScreen extends StatelessWidget {
  const NearbyHospitalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hospitals = const [
      ('City General Hospital', '1.4 km', '24/7 Emergency'),
      ('St. Mary\'s Medical Center', '2.1 km', 'ICU • Trauma'),
      ('GreenLife Hospital', '3.3 km', 'Cardiology'),
      ('PulseOne Partner Clinic', '4.0 km', 'Outpatient'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Hospitals')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: hospitals.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final h = hospitals[i];
            return ListTile(
              tileColor: AppColors.medicalWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.healthGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.local_hospital, color: AppColors.healthGreen),
              ),
              title: Text(h.$1, style: const TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text('${h.$2} • ${h.$3}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selected: ${h.$1} (mock).')),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

