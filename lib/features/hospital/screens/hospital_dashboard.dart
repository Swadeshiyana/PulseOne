import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../ui/widgets/live_pulse_icon.dart';
import 'hospital_profile_screen.dart';
import 'hospital_payment_screen.dart';

class HospitalDashboard extends StatefulWidget {
  final String hospitalId;
  const HospitalDashboard(
      {super.key, required this.hospitalId});
  @override
  State<HospitalDashboard> createState() =>
      _HospitalDashboardState();
}

class _HospitalDashboardState
    extends State<HospitalDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  bool   _isAccepting    = true;
  bool   _paymentAdded   = false;
  bool   _loadingProfile = true;
  String _hospitalName   = '';
  String _address        = '';
  int    _generalBeds    = 0;
  int    _icuBeds        = 0;
  int    _emergencyBeds  = 0;
  int    _maternityBeds  = 0;

  final List<Map<String, dynamic>> _incoming = [
    {
      'id':          'AMB-8821',
      'patientName': 'Amit Sharma',
      'condition':   'Critical',
      'type':        'Advanced Life Support (ALS)',
      'eta':         '4 mins',
      'bloodGroup':  'O+',
    },
    {
      'id':          'AMB-4092',
      'patientName': 'Priya Das',
      'condition':   'Intermediate',
      'type':        'Basic Life Support (BLS)',
      'eta':         '12 mins',
      'bloodGroup':  'B+',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadProfile();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _loadingProfile = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('hospitals')
          .doc(uid)
          .get();
      if (doc.exists && mounted) {
        final d = doc.data()!;
        setState(() {
          _hospitalName  = d['name']           ?? '';
          _address       = d['address']        ?? '';
          _isAccepting   = d['isAccepting']    ?? true;
          _generalBeds   = d['generalBeds']    ?? 0;
          _icuBeds       = d['icuBeds']        ?? 0;
          _emergencyBeds = d['emergencyBeds']  ?? 0;
          _maternityBeds = d['maternityBeds']  ?? 0;
          _paymentAdded  =
              d['paymentDetailsAdded'] == true;
          _loadingProfile = false;
        });
      } else {
        setState(() => _loadingProfile = false);
      }
    } catch (e) {
      debugPrint('=== HOSPITAL PROFILE ERROR: $e ===');
      setState(() => _loadingProfile = false);
    }
  }

  Future<void> _toggleAccepting(bool value) async {
    if (value && !_paymentAdded) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HospitalPaymentScreen(
            onSaved: () =>
                setState(() => _paymentAdded = true),
          ),
        ),
      );
      if (!_paymentAdded) return;
    }

    setState(() => _isAccepting = value);
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('hospitals')
        .doc(uid)
        .update({'isAccepting': value});
  }

  Future<void> _updateBed(
      String field, int change) async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      switch (field) {
        case 'generalBeds':
          _generalBeds =
              (_generalBeds + change).clamp(0, 999);
          break;
        case 'icuBeds':
          _icuBeds =
              (_icuBeds + change).clamp(0, 999);
          break;
        case 'emergencyBeds':
          _emergencyBeds =
              (_emergencyBeds + change).clamp(0, 999);
          break;
        case 'maternityBeds':
          _maternityBeds =
              (_maternityBeds + change).clamp(0, 999);
          break;
      }
    });

    await FirebaseFirestore.instance
        .collection('hospitals')
        .doc(uid)
        .update({
      field: FieldValue.increment(change),
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: _loadingProfile
            ? const Center(
            child: CircularProgressIndicator(
                color: AppColors.medicalBlue))
            : Column(children: [

          // ── Header ──────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(
                16, 16, 16, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D1B2A),
                  Color(0xFF1A2744),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(children: [
              Row(children: [
                const LivePulseIcon(size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        _hospitalName.isEmpty
                            ? 'Hospital Dashboard'
                            : _hospitalName,
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 16,
                          fontWeight:
                          FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.hospitalId,
                        style: TextStyle(
                          color:
                          AppColors.medicalBlue,
                          fontSize: 12,
                          fontWeight:
                          FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                      Icons.logout_rounded,
                      color: txtSec),
                  onPressed: () async {
                    await AuthService.signOut();
                    if (mounted) {
                      Navigator
                          .pushNamedAndRemoveUntil(
                          context,
                          '/',
                              (_) => false);
                    }
                  },
                ),
              ]),

              const SizedBox(height: 14),

              // ── Accept toggle ────────────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _isAccepting
                      ? AppColors.accentGreen
                      .withOpacity(0.1)
                      : AppColors.emergencyRed
                      .withOpacity(0.1),
                  borderRadius:
                  BorderRadius.circular(14),
                  border: Border.all(
                    color: _isAccepting
                        ? AppColors.accentGreen
                        .withOpacity(0.4)
                        : AppColors.emergencyRed
                        .withOpacity(0.4),
                  ),
                ),
                child: Row(children: [
                  Container(
                    padding:
                    const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (_isAccepting
                          ? AppColors
                          .accentGreen
                          : AppColors
                          .emergencyRed)
                          .withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isAccepting
                          ? Icons
                          .local_hospital_rounded
                          : Icons
                          .do_not_disturb_rounded,
                      color: _isAccepting
                          ? AppColors.accentGreen
                          : AppColors.emergencyRed,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAccepting
                              ? 'RECEIVING EMERGENCIES'
                              : 'DIVERTING TRAFFIC',
                          style: TextStyle(
                            color: _isAccepting
                                ? AppColors
                                .accentGreen
                                : AppColors
                                .emergencyRed,
                            fontSize: 13,
                            fontWeight:
                            FontWeight.w800,
                          ),
                        ),
                        Text(
                          _isAccepting
                              ? 'Accepting incoming patients'
                              : _paymentAdded
                              ? 'Toggle to accept patients'
                              : 'Add payment details first',
                          style: TextStyle(
                            color: txtSec,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isAccepting,
                    onChanged: _toggleAccepting,
                    activeColor:
                    AppColors.accentGreen,
                    inactiveThumbColor:
                    AppColors.emergencyRed,
                    inactiveTrackColor: AppColors
                        .emergencyRed
                        .withOpacity(0.3),
                  ),
                ]),
              ),

              if (!_paymentAdded) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          HospitalPaymentScreen(
                            onSaved: () => setState(
                                    () =>
                                _paymentAdded =
                                true),
                          ),
                    ),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber
                          .withOpacity(0.1),
                      borderRadius:
                      BorderRadius.circular(
                          12),
                      border: Border.all(
                          color: AppColors
                              .accentAmber
                              .withOpacity(0.4)),
                    ),
                    child: Row(children: [
                      const Icon(
                          Icons
                              .warning_amber_rounded,
                          color:
                          AppColors.accentAmber,
                          size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Add payment details '
                              'to enable patient '
                              'acceptance',
                          style: TextStyle(
                            color: AppColors
                                .accentAmber,
                            fontSize: 12,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                          Icons
                              .arrow_forward_ios_rounded,
                          color:
                          AppColors.accentAmber,
                          size: 14),
                    ]),
                  ),
                ),
              ],
            ]),
          ),

          // ── Tab bar ──────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
                16, 16, 16, 0),
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius:
                BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tab,
                indicator: BoxDecoration(
                  color: AppColors.medicalBlue,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                indicatorSize:
                TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: txtSec,
                labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        const Icon(
                            Icons
                                .emergency_rounded,
                            size: 13),
                        const SizedBox(width: 4),
                        Text(
                            'Incoming '
                                '(${_incoming.length})'),
                      ],
                    ),
                  ),
                  const Tab(text: 'Beds'),
                  const Tab(text: 'Profile'),
                ],
              ),
            ),
          ),

          // ── Tab views ────────────────────
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _incomingTab(context),
                _bedsTab(context),
                HospitalProfileScreen(
                  hospitalId: widget.hospitalId,
                  onProfileUpdated: _loadProfile,
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ── Incoming ambulances tab ───────────────────────
  Widget _incomingTab(BuildContext context) {
    if (_incoming.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_rounded,
                size: 56,
                color: context.textMuted
                    .withOpacity(0.4)),
            const SizedBox(height: 16),
            Text('No incoming ambulances',
                style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _incoming.length,
      itemBuilder: (_, i) =>
          _incomingCard(context, _incoming[i]),
    );
  }

  Widget _incomingCard(BuildContext context,
      Map<String, dynamic> p) {
    final bool isCritical =
        p['condition'] == 'Critical';
    final Color accent = isCritical
        ? AppColors.emergencyRed
        : AppColors.medicalBlue;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border:
        Border.all(color: accent.withOpacity(0.3)),
      ),
      child: Column(children: [
        // Card header
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20)),
          ),
          child: Row(children: [
            Icon(Icons.emergency_share_rounded,
                color: accent, size: 16),
            const SizedBox(width: 8),
            Text(p['id'],
                style: TextStyle(
                  color: txtMut,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                )),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentAmber
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('ETA: ${p['eta']}',
                  style: const TextStyle(
                    color: AppColors.accentAmber,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  )),
            ),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text('Patient',
                        style: TextStyle(
                            color: txtMut,
                            fontSize: 11)),
                    Text(p['patientName'],
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        )),
                  ],
                ),
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.end,
                  children: [
                    Text('Blood Group',
                        style: TextStyle(
                            color: txtMut,
                            fontSize: 11)),
                    Text(p['bloodGroup'],
                        style: const TextStyle(
                          color: AppColors.emergencyRed,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        )),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.08),
                borderRadius:
                BorderRadius.circular(10),
              ),
              child: Row(children: [
                Icon(Icons.info_outline_rounded,
                    color: accent, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${p['condition']} · ${p['type']}',
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 14),

            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(
                      Icons.call_rounded, size: 16),
                  label: const Text('Call Ambulance'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                    AppColors.medicalBlue,
                    side: const BorderSide(
                        color: AppColors.medicalBlue),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 11),
                  ),
                  onPressed: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(
                        content:
                        Text('Calling ambulance…'),
                        backgroundColor:
                        AppColors.medicalBlue,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                                Radius.circular(12))),
                        margin: EdgeInsets.all(16),
                      )),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                      Icons.check_circle_rounded,
                      size: 16),
                  label: const Text('Prepare ER'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 11),
                  ),
                  onPressed: () {
                    setState(() =>
                        _incoming.remove(p));
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(
                      content:
                      Text('ER Team Alerted!'),
                      backgroundColor:
                      AppColors.accentGreen,
                      behavior:
                      SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.all(
                              Radius.circular(12))),
                      margin: EdgeInsets.all(16),
                    ));
                  },
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  // ── Beds tab ──────────────────────────────────────
  Widget _bedsTab(BuildContext context) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [

        // Save to Firestore info
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.medicalBlue
                .withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppColors.medicalBlue
                    .withOpacity(0.2)),
          ),
          child: Row(children: [
            const Icon(Icons.sync_rounded,
                color: AppColors.medicalBlue,
                size: 16),
            const SizedBox(width: 8),
            Text(
              'Bed counts sync to database instantly',
              style: TextStyle(
                  color: txtSec, fontSize: 12),
            ),
          ]),
        ),

        GridView.count(
          shrinkWrap: true,
          physics:
          const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.95,
          children: [
            _bedCard(
              context,
              'Emergency',
              _emergencyBeds,
              Icons.emergency_rounded,
              AppColors.emergencyRed,
              'emergencyBeds',
            ),
            _bedCard(
              context,
              'ICU / Ventilator',
              _icuBeds,
              Icons.monitor_heart_rounded,
              AppColors.medicalBlue,
              'icuBeds',
            ),
            _bedCard(
              context,
              'General Ward',
              _generalBeds,
              Icons.bed_rounded,
              AppColors.accentGreen,
              'generalBeds',
            ),
            _bedCard(
              context,
              'Maternity',
              _maternityBeds,
              Icons.child_care_rounded,
              const Color(0xFFEC407A),
              'maternityBeds',
            ),
          ],
        ),
      ]),
    );
  }

  Widget _bedCard(
      BuildContext context,
      String title,
      int count,
      IconData icon,
      Color color,
      String field,
      ) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border:
        Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: txtSec,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 6),
          Text('$count',
              style: TextStyle(
                color: color,
                fontSize: 32,
                fontWeight: FontWeight.w900,
              )),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () =>
                    _updateBed(field, -1),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.remove_rounded,
                      color: color, size: 18),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () =>
                    _updateBed(field, 1),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.add_rounded,
                      color: color, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}