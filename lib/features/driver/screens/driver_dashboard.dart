import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../ui/widgets/live_pulse_icon.dart';
import 'driver_profile_screen.dart';
import 'driver_payment_screen.dart';
import 'driver_earnings_screen.dart';
import 'driver_location_service.dart';

class DriverDashboard extends StatefulWidget {
  final bool   isAmbulance;
  final String driverId;
  const DriverDashboard({
    super.key,
    required this.isAmbulance,
    required this.driverId,
  });
  @override
  State<DriverDashboard> createState() =>
      _DriverDashboardState();
}

class _DriverDashboardState
    extends State<DriverDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  bool   _isOnline           = false;
  bool   _paymentAdded       = false;
  bool   _loadingProfile     = true;
  String _driverName         = '';
  String _vehicleNumber      = '';
  String _vehicleType        = '';
  final  DriverLocationService _locationService =
  DriverLocationService();

  final List<Map<String, dynamic>> _requests = [
    {
      'id':          'REQ-8821',
      'type':        'Ambulance (BLS)',
      'patientName': 'Swadesh Mondal',
      'pickup':      'IEM Kolkata',
      'dropoff':     'Apollo Hospital',
      'price':       '₹800',
      'isEmergency': true,
    },
    {
      'id':          'REQ-4092',
      'type':        'Pulse Sedan',
      'patientName': 'Amit Sharma',
      'pickup':      'Sector V Tech Park',
      'dropoff':     'AMRI Hospital',
      'price':       '₹250',
      'isEmergency': false,
    },
    {
      'id':          'REQ-9102',
      'type':        'Ambulance (ALS)',
      'patientName': 'Priya Das',
      'pickup':      'Salt Lake Stadium',
      'dropoff':     'NRS Medical',
      'price':       '₹2500',
      'isEmergency': true,
    },
  ];

  List<Map<String, dynamic>> get _filteredRequests =>
      _requests
          .where((r) =>
      r['isEmergency'] == widget.isAmbulance)
          .toList();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadProfile();
  }

  @override
  void dispose() {
    _tab.dispose();
    if (_isOnline) _locationService.stopTracking();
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
          .collection('drivers')
          .doc(uid)
          .get();
      if (doc.exists && mounted) {
        final data = doc.data()!;
        setState(() {
          _driverName    = data['name']        ?? '';
          _vehicleNumber = data['vehicleNumber'] ?? '';
          _vehicleType   = data['vehicleType']  ?? '';
          _paymentAdded  =
              data['paymentDetailsAdded'] == true;
          _loadingProfile = false;
        });
      } else {
        setState(() => _loadingProfile = false);
      }
    } catch (e) {
      setState(() => _loadingProfile = false);
    }
  }

  Future<void> _toggleOnline(bool value) async {
    if (value && !_paymentAdded) {
      // Block going online without payment details
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DriverPaymentScreen(
              onSaved: () {
                setState(() => _paymentAdded = true);
              }),
        ),
      );
      if (!_paymentAdded) return;
    }

    setState(() => _isOnline = value);

    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance
        .collection('drivers')
        .doc(uid)
        .update({'isOnline': value});

    if (value) {
      _locationService.startTracking(uid);
    } else {
      _locationService.stopTracking();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg       = context.bgDark;
    final card     = context.bgCard;
    final txtPri   = context.textPrimary;
    final txtSec   = context.textSecondary;
    final txtMut   = context.textMuted;
    final surface  = context.bgSurface;

    final Color accent = widget.isAmbulance
        ? AppColors.emergencyRed
        : AppColors.accentAmber;

    final String unitLabel = widget.isAmbulance
        ? 'Ambulance Unit'
        : 'Pulse Cab Unit';

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: _loadingProfile
            ? Center(
            child: CircularProgressIndicator(
                color: accent))
            : Column(children: [

          // ── Header ──────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(
                16, 16, 16, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.isAmbulance
                    ? [
                  const Color(0xFF1A0505),
                  const Color(0xFF2A0A0A),
                ]
                    : [
                  const Color(0xFF1F1800),
                  const Color(0xFF2A2200),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius
                  .only(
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
                      Text(unitLabel,
                          style: TextStyle(
                            color: accent,
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w800,
                          )),
                      Text(
                        _driverName.isEmpty
                            ? widget.driverId
                            : _driverName,
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 14,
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
                    if (_isOnline) {
                      _locationService
                          .stopTracking();
                    }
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

              const SizedBox(height: 16),

              // ── Online toggle ────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isOnline
                      ? AppColors.accentGreen
                      .withOpacity(0.1)
                      : surface.withOpacity(0.5),
                  borderRadius:
                  BorderRadius.circular(16),
                  border: Border.all(
                    color: _isOnline
                        ? AppColors.accentGreen
                        .withOpacity(0.4)
                        : txtMut.withOpacity(0.2),
                  ),
                ),
                child: Row(children: [
                  Container(
                    padding:
                    const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (_isOnline
                          ? AppColors
                          .accentGreen
                          : txtMut)
                          .withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isOnline
                          ? Icons.wifi_rounded
                          : Icons
                          .wifi_off_rounded,
                      color: _isOnline
                          ? AppColors.accentGreen
                          : txtMut,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        Text(
                          _isOnline
                              ? 'You are ONLINE'
                              : 'You are OFFLINE',
                          style: TextStyle(
                            color: _isOnline
                                ? AppColors
                                .accentGreen
                                : txtMut,
                            fontSize: 15,
                            fontWeight:
                            FontWeight.w800,
                          ),
                        ),
                        Text(
                          _isOnline
                              ? 'Receiving requests · '
                              'Location live'
                              : _paymentAdded
                              ? 'Toggle to go '
                              'online'
                              : 'Add payment '
                              'details first',
                          style: TextStyle(
                            color: txtSec,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isOnline,
                    onChanged: _toggleOnline,
                    activeColor:
                    AppColors.accentGreen,
                    inactiveThumbColor: txtMut,
                    inactiveTrackColor:
                    txtMut.withOpacity(0.2),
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
                          DriverPaymentScreen(
                            onSaved: () => setState(
                                    () => _paymentAdded =
                                true),
                          ),
                    ),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors
                          .accentAmber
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
                          color: AppColors
                              .accentAmber,
                          size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Add payment details '
                              'to go online',
                          style: TextStyle(
                            color:
                            AppColors.accentAmber,
                            fontSize: 12,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                          Icons
                              .arrow_forward_ios_rounded,
                          color: AppColors
                              .accentAmber,
                          size: 14),
                    ]),
                  ),
                ),
              ],
            ]),
          ),

          // ── Tab bar ──────────────────────────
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
                  color: accent,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                indicatorSize:
                TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: widget.isAmbulance
                    ? Colors.white
                    : Colors.black87,
                unselectedLabelColor: txtSec,
                labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
                tabs: const [
                  Tab(text: 'Requests'),
                  Tab(text: 'Profile'),
                  Tab(text: 'Earnings'),
                ],
              ),
            ),
          ),

          // ── Tab views ────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _requestsTab(context, accent),
                DriverProfileScreen(
                  driverId: widget.driverId,
                  isAmbulance: widget.isAmbulance,
                  onProfileUpdated: _loadProfile,
                ),
                DriverEarningsScreen(
                    isAmbulance:
                    widget.isAmbulance),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _requestsTab(
      BuildContext context, Color accent) {
    final txtSec = context.textSecondary;

    if (!_isOnline) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 64,
                color: context.textMuted
                    .withOpacity(0.4)),
            const SizedBox(height: 16),
            Text('Go online to receive requests',
                style: TextStyle(
                  color: txtSec,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
      );
    }

    final list = _filteredRequests;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_rounded,
                size: 64,
                color: context.textMuted
                    .withOpacity(0.4)),
            const SizedBox(height: 16),
            Text('No requests right now',
                style: TextStyle(
                    color: txtSec, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) =>
          _requestCard(context, list[i], accent, i),
    );
  }

  Widget _requestCard(BuildContext context,
      Map<String, dynamic> req, Color accent,
      int index) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border:
        Border.all(color: accent.withOpacity(0.3)),
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.1),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20)),
          ),
          child: Row(children: [
            Icon(
              req['isEmergency'] == true
                  ? Icons.emergency_rounded
                  : Icons.local_taxi_rounded,
              color: accent,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(req['type'],
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                )),
            const Spacer(),
            Text(req['price'],
                style: TextStyle(
                  color: txtPri,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                )),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text('Patient: ${req['patientName']}',
                  style: TextStyle(
                    color: txtPri,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  )),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.my_location_rounded,
                    color: AppColors.accentGreen,
                    size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(req['pickup'],
                      style: TextStyle(
                          color: txtSec,
                          fontSize: 13)),
                ),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(
                    Icons.local_hospital_rounded,
                    color: AppColors.emergencyRed,
                    size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(req['dropoff'],
                      style: TextStyle(
                          color: txtSec,
                          fontSize: 13)),
                ),
              ]),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() =>
                        _requests.removeWhere((r) =>
                        r['id'] == req['id']));
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(
                      content: const Text(
                          'Request Accepted!'),
                      backgroundColor: accent,
                      behavior:
                      SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              12)),
                      margin:
                      const EdgeInsets.all(16),
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize:
                    const Size(double.infinity, 46),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'ACCEPT REQUEST',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: widget.isAmbulance
                          ? Colors.white
                          : Colors.black87,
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
}