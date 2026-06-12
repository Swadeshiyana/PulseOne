import 'package:flutter/material.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../ui/widgets/live_pulse_icon.dart';

class HealthTrackingSubscriptionScreen
    extends StatefulWidget {
  const HealthTrackingSubscriptionScreen({super.key});
  @override
  State<HealthTrackingSubscriptionScreen> createState() =>
      _HealthTrackingSubscriptionScreenState();
}

class _HealthTrackingSubscriptionScreenState
    extends State<HealthTrackingSubscriptionScreen> {
  int _selectedPlan = 1;

  final List<Map<String, dynamic>> _plans = [
    {
      'name': 'Basic',
      'price': 99,
      'period': 'month',
      'color': AppColors.medicalBlue,
      'bg': Color(0xFF0D1B2A),
      'icon': Icons.favorite_outline_rounded,
      'features': [
        'Daily heart rate monitoring',
        'Step counter & calories',
        'Sleep tracking',
        'Weekly health reports',
        'Emergency SOS alert',
      ],
      'missing': [
        'ECG analysis',
        'Blood oxygen (SpO2)',
        'Priority ambulance booking',
        'Doctor consultation',
      ],
    },
    {
      'name': 'Pro',
      'price': 299,
      'period': 'month',
      'color': AppColors.emergencyRed,
      'bg': Color(0xFF1A0505),
      'icon': Icons.monitor_heart_rounded,
      'badge': 'POPULAR',
      'features': [
        'Everything in Basic',
        'ECG analysis & alerts',
        'Blood oxygen (SpO2)',
        'Blood pressure tracking',
        'Priority ambulance booking',
        'Monthly doctor consultation',
        'Medication reminders',
        'Family member tracking (3)',
      ],
      'missing': [
        'Unlimited doctor consultation',
        'Dedicated health manager',
      ],
    },
    {
      'name': 'Elite',
      'price': 699,
      'period': 'month',
      'color': AppColors.accentAmber,
      'bg': Color(0xFF1F1800),
      'icon': Icons.workspace_premium_rounded,
      'badge': 'BEST',
      'features': [
        'Everything in Pro',
        'Unlimited doctor consultation',
        'Dedicated health manager',
        'Ambulance on-demand (2/month)',
        'Hospital bed pre-booking',
        'Family member tracking (10)',
        'Annual health checkup',
        'Detailed AI health insights',
        '24/7 emergency support line',
      ],
      'missing': [],
    },
  ];

  final List<Map<String, dynamic>> _vitals = [
    {
      'label': 'Heart Rate',
      'value': '72',
      'unit': 'bpm',
      'icon': Icons.favorite_rounded,
      'color': AppColors.emergencyRed,
      'status': 'Normal',
      'statusColor': AppColors.accentGreen,
    },
    {
      'label': 'Blood Oxygen',
      'value': '98',
      'unit': '%',
      'icon': Icons.water_drop_rounded,
      'color': AppColors.medicalBlue,
      'status': 'Normal',
      'statusColor': AppColors.accentGreen,
    },
    {
      'label': 'Steps Today',
      'value': '6,240',
      'unit': 'steps',
      'icon': Icons.directions_walk_rounded,
      'color': AppColors.accentGreen,
      'status': 'Active',
      'statusColor': AppColors.accentGreen,
    },
    {
      'label': 'Sleep',
      'value': '7.2',
      'unit': 'hrs',
      'icon': Icons.bedtime_rounded,
      'color': AppColors.accentPurple,
      'status': 'Good',
      'statusColor': AppColors.accentGreen,
    },
  ];

  final List<int> _weeklyHR = [68, 74, 72, 80, 71, 75, 72];
  final List<String> _days  = ['M','T','W','T','F','S','S'];

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: bg,
              expandedHeight: 120,
              pinned: true,
              leading: IconButton(
                icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: txtPri),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  padding: const EdgeInsets.fromLTRB(
                      20, 60, 20, 0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0D1B2A),
                        bg,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Row(children: [
                    const LivePulseIcon(size: 40),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Text('Health Tracker',
                            style: TextStyle(
                              color: txtPri,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            )),
                        Text('Monitor your vitals 24/7',
                            style: TextStyle(
                              color: txtSec,
                              fontSize: 12,
                            )),
                      ],
                    ),
                  ]),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    _sectionLabel('Live Vitals', txtPri),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                      const NeverScrollableScrollPhysics(),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: _vitals.length,
                      itemBuilder: (_, i) =>
                          _vitalCard(context, _vitals[i]),
                    ),

                    const SizedBox(height: 24),
                    _sectionLabel(
                        'Weekly Heart Rate', txtPri),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius:
                        BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.emergencyRed
                              .withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(
                                Icons.favorite_rounded,
                                color:
                                AppColors.emergencyRed,
                                size: 18),
                            const SizedBox(width: 8),
                            Text('Avg: 73 bpm',
                                style: TextStyle(
                                  color: txtPri,
                                  fontWeight:
                                  FontWeight.w700,
                                )),
                            const Spacer(),
                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors
                                    .accentGreen
                                    .withOpacity(0.12),
                                borderRadius:
                                BorderRadius.circular(
                                    6),
                              ),
                              child: const Text('Normal',
                                  style: TextStyle(
                                    color: AppColors
                                        .accentGreen,
                                    fontSize: 11,
                                    fontWeight:
                                    FontWeight.w700,
                                  )),
                            ),
                          ]),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 80,
                            child: Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: List.generate(
                                _weeklyHR.length,
                                    (i) {
                                  final max =
                                  _weeklyHR.reduce(
                                          (a, b) =>
                                      a > b
                                          ? a
                                          : b);
                                  final ratio =
                                      _weeklyHR[i] / max;
                                  final isToday = i ==
                                      _weeklyHR.length - 1;
                                  return Expanded(
                                    child: Padding(
                                      padding:
                                      const EdgeInsets
                                          .symmetric(
                                          horizontal:
                                          3),
                                      child: Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .end,
                                        children: [
                                          Text(
                                              '${_weeklyHR[i]}',
                                              style: TextStyle(
                                                color: isToday
                                                    ? AppColors.emergencyRed
                                                    : txtMut,
                                                fontSize: 9,
                                                fontWeight:
                                                FontWeight
                                                    .w600,
                                              )),
                                          const SizedBox(
                                              height: 4),
                                          AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds:
                                                600),
                                            height:
                                            60 * ratio,
                                            decoration:
                                            BoxDecoration(
                                              gradient:
                                              LinearGradient(
                                                colors: isToday
                                                    ? AppColors
                                                    .emergencyGradient
                                                    : [
                                                  AppColors
                                                      .medicalBlue
                                                      .withOpacity(
                                                      0.4),
                                                  AppColors
                                                      .medicalBlue
                                                      .withOpacity(
                                                      0.7),
                                                ],
                                                begin: Alignment
                                                    .bottomCenter,
                                                end: Alignment
                                                    .topCenter,
                                              ),
                                              borderRadius:
                                              BorderRadius
                                                  .circular(
                                                  6),
                                            ),
                                          ),
                                          const SizedBox(
                                              height: 4),
                                          Text(_days[i],
                                              style: TextStyle(
                                                color: txtMut,
                                                fontSize: 10,
                                                fontWeight:
                                                FontWeight
                                                    .w600,
                                              )),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    _sectionLabel("Today's Tips", txtPri),
                    const SizedBox(height: 12),
                    _healthTip(
                      context,
                      Icons.water_drop_rounded,
                      AppColors.medicalBlue,
                      'Stay Hydrated',
                      'Drink at least 8 glasses of '
                          'water today. You\'ve had 5 so far.',
                    ),
                    const SizedBox(height: 10),
                    _healthTip(
                      context,
                      Icons.directions_walk_rounded,
                      AppColors.accentGreen,
                      'Step Goal',
                      'You\'re 3,760 steps away from '
                          'your daily goal of 10,000.',
                    ),
                    const SizedBox(height: 10),
                    _healthTip(
                      context,
                      Icons.bedtime_rounded,
                      AppColors.accentPurple,
                      'Sleep Schedule',
                      'Consistent sleep improves heart '
                          'health. Aim for 10:30 PM tonight.',
                    ),

                    const SizedBox(height: 28),
                    _sectionLabel(
                        'Subscription Plans', txtPri),
                    const SizedBox(height: 6),
                    Text(
                      'Unlock advanced health monitoring '
                          'and priority emergency services.',
                      style: TextStyle(
                        color: txtSec,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: List.generate(3, (i) {
                        final plan = _plans[i];
                        final Color accent =
                        plan['color'] as Color;
                        final bool active =
                            _selectedPlan == i;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(
                                    () => _selectedPlan = i),
                            child: AnimatedContainer(
                              duration: const Duration(
                                  milliseconds: 200),
                              margin:
                              const EdgeInsets.only(
                                  right: 8),
                              padding:
                              const EdgeInsets.symmetric(
                                  vertical: 10),
                              decoration: BoxDecoration(
                                color: active
                                    ? accent
                                    .withOpacity(0.15)
                                    : surface,
                                borderRadius:
                                BorderRadius.circular(
                                    12),
                                border: Border.all(
                                  color: active
                                      ? accent
                                      : txtMut
                                      .withOpacity(0.2),
                                  width: active ? 1.5 : 1,
                                ),
                              ),
                              child:
                              Column(children: [
                                Icon(
                                    plan['icon']
                                    as IconData,
                                    color: active
                                        ? accent
                                        : txtMut,
                                    size: 20),
                                const SizedBox(height: 4),
                                Text(plan['name'],
                                    style: TextStyle(
                                      color: active
                                          ? accent
                                          : txtMut,
                                      fontSize: 11,
                                      fontWeight:
                                      FontWeight.w700,
                                    )),
                              ]),
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 16),
                    _planDetailCard(
                        context, _plans[_selectedPlan]),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vitalCard(BuildContext context,
      Map<String, dynamic> v) {
    final card   = context.bgCard;
    final txtMut = context.textMuted;
    final txtSec = context.textSecondary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: (v['color'] as Color).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              Icon(v['icon'] as IconData,
                  color: v['color'] as Color, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: (v['statusColor'] as Color)
                      .withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(v['status'],
                    style: TextStyle(
                      color: v['statusColor'] as Color,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ],
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: v['value'],
                  style: TextStyle(
                    color: v['color'] as Color,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: ' ${v['unit']}',
                  style: TextStyle(
                    color: txtMut,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(v['label'],
              style: TextStyle(
                color: txtSec,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }

  Widget _healthTip(BuildContext context, IconData icon,
      Color color, String title, String body) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: color.withOpacity(0.2)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 3),
              Text(body,
                  style: TextStyle(
                    color: txtSec,
                    fontSize: 12,
                  )),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _planDetailCard(BuildContext context,
      Map<String, dynamic> plan) {
    final Color accent = plan['color'] as Color;
    final Color bg     = plan['bg'] as Color;
    final List<String> features =
    List<String>.from(plan['features']);
    final List<String> missing =
    List<String>.from(plan['missing']);
    final bool hasBadge = plan.containsKey('badge');
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.1),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24)),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(plan['icon'] as IconData,
                  color: accent, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(plan['name'],
                    style: TextStyle(
                      color: accent,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    )),
                RichText(
                  text: TextSpan(children: [
                    TextSpan(
                      text: '₹${plan['price']}',
                      style: TextStyle(
                        color: txtPri,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextSpan(
                      text: ' / ${plan['period']}',
                      style: TextStyle(
                        color: txtSec,
                        fontSize: 13,
                      ),
                    ),
                  ]),
                ),
              ],
            ),
            const Spacer(),
            if (hasBadge)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(plan['badge'],
                    style: TextStyle(
                      color: plan['name'] == 'Elite'
                          ? Colors.black87
                          : Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    )),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              ...features.map((f) => Padding(
                padding:
                const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  Icon(Icons.check_circle_rounded,
                      color: accent, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(f,
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        )),
                  ),
                ]),
              )),
              if (missing.isNotEmpty) ...[
                const SizedBox(height: 4),
                ...missing.map((f) => Padding(
                  padding: const EdgeInsets.only(
                      bottom: 10),
                  child: Row(children: [
                    Icon(
                        Icons.remove_circle_outline,
                        color: txtMut,
                        size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(f,
                          style: TextStyle(
                            color: txtMut,
                            fontSize: 13,
                          )),
                    ),
                  ]),
                )),
              ],
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(colors: [
                    accent.withOpacity(0.8),
                    accent,
                  ]),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        SnackBar(
                          content: Text(
                              '${plan['name']} plan coming '
                                  'soon — Firebase billing '
                                  'integration pending.'),
                          backgroundColor: accent,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(12)),
                          margin: const EdgeInsets.all(16),
                        ),
                      ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor:
                    plan['name'] == 'Elite'
                        ? Colors.black87
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14),
                  ),
                  child: Text(
                    'Subscribe to ${plan['name']}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _sectionLabel(String text, Color color) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(text,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            )),
      );
}