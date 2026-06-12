import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'service_booking_screen.dart';

class SpecialCareScreen extends StatefulWidget {
  final Position? userPosition;
  const SpecialCareScreen({super.key, this.userPosition});
  @override
  State<SpecialCareScreen> createState() =>
      _SpecialCareScreenState();
}

class _SpecialCareScreenState extends State<SpecialCareScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _pregnancyPlans = [
    {
      'title': 'Basic Pregnancy Care',
      'price': 2999,
      'period': 'month',
      'color': Color(0xFFEC407A),
      'features': [
        'Monthly OB-GYN consultation',
        'Weekly health check reminders',
        'Diet & nutrition guidance',
        'Emergency SOS (24/7)',
        'Lab test booking assistance',
      ],
    },
    {
      'title': 'Premium Maternity Plan',
      'price': 5999,
      'period': 'month',
      'color': Color(0xFFEC407A),
      'badge': 'POPULAR',
      'features': [
        'Weekly OB-GYN consultation',
        'Dedicated midwife support',
        'Home sample collection',
        'Nutrition & yoga sessions',
        'Hospital bed pre-booking',
        'Medicine delivery to door',
        'Baby shower planning assist',
        'Emergency ambulance (BLS)',
      ],
    },
  ];

  final List<Map<String, dynamic>> _elderlyPlans = [
    {
      'title': 'Senior Basic Care',
      'price': 1999,
      'period': 'month',
      'color': Color(0xFFFFB300),
      'features': [
        'Monthly doctor checkup',
        'Medication reminders (daily)',
        'Emergency SOS button',
        'Blood pressure monitoring',
        'Weekly wellness calls',
      ],
    },
    {
      'title': 'Senior Premium Care',
      'price': 4999,
      'period': 'month',
      'color': Color(0xFFFFB300),
      'badge': 'BEST VALUE',
      'features': [
        'Weekly doctor home visit',
        'Daily medication delivery',
        'Physiotherapy (3x/week)',
        'Dedicated care manager',
        'Family health reports',
        'Hospital escort service',
        'Dietitian consultation',
        'Emergency ambulance priority',
      ],
    },
  ];

  // ── Reminders data ────────────────────────────────────
  final List<Map<String, dynamic>> _reminders = [
    {
      'title': 'OB-GYN checkup',
      'date': '15 Mar',
      'color': AppColors.emergencyRed,
    },
    {
      'title': 'Blood tests due',
      'date': '20 Mar',
      'color': AppColors.accentAmber,
    },
    {
      'title': 'Scan appointment',
      'date': '28 Mar',
      'color': AppColors.medicalBlue,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: txtPri,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Special Care',
            style: TextStyle(color: txtPri)),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: const Color(0xFFEC407A),
          labelColor: const Color(0xFFEC407A),
          unselectedLabelColor: txtSec,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w700),
          tabs: const [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pregnant_woman_rounded, size: 16),
                  SizedBox(width: 6),
                  Text('Pregnancy Care'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.elderly_rounded, size: 16),
                  SizedBox(width: 6),
                  Text('Elderly Care'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _planList(context, _pregnancyPlans),
          _planList(context, _elderlyPlans),
        ],
      ),
    );
  }

  // ── context passed as parameter to ALL helpers ────────

  Widget _planList(
      BuildContext context, List<Map<String, dynamic>> plans) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [

        ...plans.map((p) => _planCard(context, p)),

        const SizedBox(height: 20),

        // ── Reminders card ──────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppColors.medicalBlue
                    .withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(
                  Icons.notifications_active_rounded,
                  color: AppColors.medicalBlue,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Appointment Reminders',
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ]),
              const SizedBox(height: 12),

              ..._reminders.map((r) => _reminderRow(
                context,
                r['title'],
                r['date'],
                r['color'] as Color,
              )),

              const SizedBox(height: 12),

              // ── Medicine delivery strip ───────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.medicalBlue
                      .withOpacity(0.08),
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: Row(children: [
                  const Icon(
                    Icons.local_shipping_rounded,
                    color: AppColors.medicalBlue,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Medicine delivery active · '
                          'Next delivery: 18 Mar',
                      style: TextStyle(
                        color: txtSec,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _reminderRow(BuildContext context,
      String title, String date, Color color) {
    final txtPri = context.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: txtPri,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          date,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ]),
    );
  }

  Widget _planCard(
      BuildContext context, Map<String, dynamic> p) {
    final Color color = p['color'] as Color;
    final List<String> features =
    List<String>.from(p['features'] as List);
    final bool hasBadge = p.containsKey('badge');
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: [

        // ── Card header ────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20)),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    p['title'],
                    style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(
                        text: '₹${p['price']}',
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${p['period']}',
                        style: TextStyle(
                          color: txtSec,
                          fontSize: 13,
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
            if (hasBadge)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius:
                  BorderRadius.circular(8),
                ),
                child: Text(
                  p['badge'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ]),
        ),

        // ── Features + button ──────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            ...features.map((f) => Padding(
              padding:
              const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: color,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    f,
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 13,
                    ),
                  ),
                ),
              ]),
            )),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceBookingScreen(
                      args: ServiceBookingArgs(
                        serviceType: 'Special Care Plan',
                        serviceName: p['title'],
                        serviceDetail:
                        '₹${p['price']}/${p['period']}'
                            ' subscription',
                        bookingFee: 249,
                        location:
                        'Your registered address',
                      ),
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  color.withOpacity(0.15),
                  foregroundColor: color,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 13),
                ),
                child: Text(
                  'Subscribe · ₹${p['price']}/${p['period']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}