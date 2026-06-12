import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../ui/widgets/live_pulse_icon.dart';
import '../../../features/auth/services/auth_service.dart';

class UserHistoryScreen extends StatefulWidget {
  const UserHistoryScreen({super.key});
  @override
  State<UserHistoryScreen> createState() =>
      _UserHistoryScreenState();
}

class _UserHistoryScreenState
    extends State<UserHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  List<Map<String, dynamic>> _allBookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Load all bookings from Firestore ──────────────
  Future<void> _loadBookings() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final snap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();

      if (mounted) {
        setState(() {
          _allBookings = snap.docs
              .map((d) => d.data())
              .toList();
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('=== BOOKINGS LOAD ERROR: $e ===');
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Filter by service type ────────────────────────
  List<Map<String, dynamic>> _byType(String type) =>
      _allBookings
          .where((b) =>
          (b['serviceType'] as String? ?? '')
              .toLowerCase()
              .contains(type.toLowerCase()))
          .toList();

  List<Map<String, dynamic>> get _ambulance =>
      _byType('ambulance');
  List<Map<String, dynamic>> get _cab =>
      _byType('cab');
  List<Map<String, dynamic>> get _services =>
      _allBookings
          .where((b) {
        final t =
        (b['serviceType'] as String? ?? '')
            .toLowerCase();
        return !t.contains('ambulance') &&
            !t.contains('cab');
      })
          .toList();

  int get _totalSpend => _allBookings.fold<int>(
      0, (s, b) => s + ((b['amountPaid'] ?? 0) as int));

  @override
  Widget build(BuildContext context) {
    final bg = context.bgDark;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: _loading
            ? const Center(
            child: CircularProgressIndicator(
                color: AppColors.emergencyRed))
            : Column(children: [
          _buildHeader(context),
          _buildSummaryRow(context),
          _buildTabBar(context),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildBookingList(
                    context, _ambulance,
                    Icons.emergency_rounded,
                    'No ambulance bookings yet'),
                _buildBookingList(
                    context, _cab,
                    Icons.local_taxi_rounded,
                    'No cab bookings yet'),
                _buildBookingList(
                    context, _services,
                    Icons.medical_services_rounded,
                    'No service bookings yet'),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Container(
      padding:
      const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0D1B2A),
            Color(0xFF1A2744)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(children: [
        IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: txtPri,
              size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        const LivePulseIcon(size: 38),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Medical History',
                style: TextStyle(
                  color: txtPri,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                )),
            Text('All bookings & records',
                style: TextStyle(
                  color: txtSec,
                  fontSize: 12,
                )),
          ],
        ),
        const Spacer(),
        IconButton(
          icon: Icon(Icons.refresh_rounded,
              color: txtSec),
          onPressed: () {
            setState(() => _loading = true);
            _loadBookings();
          },
        ),
      ]),
    );
  }

  Widget _buildSummaryRow(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(children: [
        _summaryChip(
            context,
            Icons.receipt_long_rounded,
            '${_allBookings.length}',
            'Bookings',
            AppColors.medicalBlue),
        const SizedBox(width: 12),
        _summaryChip(
            context,
            Icons.currency_rupee_rounded,
            '$_totalSpend',
            'Total Spent',
            AppColors.accentAmber),
        const SizedBox(width: 12),
        _summaryChip(
            context,
            Icons.local_hospital_rounded,
            '${_services.length}',
            'Services',
            AppColors.accentGreen),
      ]),
    );
  }

  Widget _summaryChip(BuildContext context,
      IconData icon, String value, String label,
      Color color) {
    final card   = context.bgCard;
    final txtMut = context.textMuted;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border:
          Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              )),
          Text(label,
              style: TextStyle(
                color: txtMut,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final surface = context.bgSurface;
    final txtSec  = context.textSecondary;

    return Padding(
      padding:
      const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: TabBar(
          controller: _tabCtrl,
          labelPadding: EdgeInsets.zero, // <-- Fixes the overflow padding issue
          indicator: BoxDecoration(
            gradient: const LinearGradient(
                colors: AppColors.emergencyGradient),
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: txtSec,
          labelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700),
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emergency_rounded, size: 13),
                  const SizedBox(width: 4),
                  Flexible( // <-- Fixes the text pushing out of bounds
                    child: Text('Amb (${_ambulance.length})',
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_taxi_rounded, size: 13),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('Cab (${_cab.length})',
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.medical_services_rounded, size: 13),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('Services (${_services.length})',
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Generic booking list ──────────────────────────
  Widget _buildBookingList(
      BuildContext context,
      List<Map<String, dynamic>> list,
      IconData emptyIcon,
      String emptyMsg,
      ) {
    if (list.isEmpty) {
      return _emptyState(context, emptyIcon, emptyMsg);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) =>
          _bookingCard(context, list[i]),
    );
  }

  // ── Booking card (works for all types) ───────────
  Widget _bookingCard(BuildContext context,
      Map<String, dynamic> b) {
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    final String serviceType =
        b['serviceType'] ?? 'Service';
    final String serviceName =
        b['serviceName'] ?? '';
    final String serviceDetail =
        b['serviceDetail'] ?? '';
    final String bookingId =
        b['bookingId'] ?? 'BK-000000';
    final String paymentId =
        b['paymentId'] ?? '';
    final int amount  = (b['amountPaid'] ?? 0) as int;
    final String status = b['status'] ?? 'Confirmed';
    final String? slotDate = b['slotDate'];
    final String? slotTime = b['slotTime'];

    final Color statusColor =
    status == 'Confirmed' || status == 'Completed'
        ? AppColors.accentGreen
        : AppColors.emergencyRed;

    // Pick accent color by type
    Color accent = AppColors.medicalBlue;
    IconData icon = Icons.medical_services_rounded;
    if (serviceType.toLowerCase().contains('ambulance')) {
      accent = AppColors.emergencyRed;
      icon   = Icons.emergency_rounded;
    } else if (serviceType.toLowerCase().contains('cab')) {
      accent = AppColors.accentAmber;
      icon   = Icons.local_taxi_rounded;
    } else if (serviceType.toLowerCase().contains('lab')) {
      accent = AppColors.accentPurple;
      icon   = Icons.biotech_rounded;
    } else if (serviceType.toLowerCase().contains('video')) {
      accent = AppColors.accentGreen;
      icon   = Icons.video_call_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: accent.withOpacity(0.2)),
      ),
      child: Column(children: [

        // ── Card header ─────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20)),
          ),
          child: Row(children: [
            Icon(icon, color: accent, size: 16),
            const SizedBox(width: 8),
            Text(bookingId,
                style: TextStyle(
                  color: txtSec,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                )),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: statusColor.withOpacity(0.3)),
              ),
              child: Text(status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  )),
            ),
          ]),
        ),

        // ── Card body ───────────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(serviceName,
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(serviceDetail,
                  style: TextStyle(
                    color: txtSec,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),

              if (slotDate != null || slotTime != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(children: [
                    if (slotDate != null) ...[
                      Icon(Icons.calendar_today_rounded,
                          color: AppColors.medicalBlue,
                          size: 12),
                      const SizedBox(width: 4),
                      Text(slotDate,
                          style: TextStyle(
                            color: txtSec,
                            fontSize: 11,
                          )),
                      const SizedBox(width: 12),
                    ],
                    if (slotTime != null) ...[
                      Icon(Icons.access_time_rounded,
                          color: AppColors.accentGreen,
                          size: 12),
                      const SizedBox(width: 4),
                      Text(slotTime,
                          style: TextStyle(
                            color: txtSec,
                            fontSize: 11,
                          )),
                    ],
                  ]),
                ),

              const SizedBox(height: 12),
              Divider(color: context.divider),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text('₹$amount',
                          style: TextStyle(
                            color: txtPri,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          )),
                      Text(paymentId,
                          style: TextStyle(
                            color: txtMut,
                            fontSize: 10,
                          )),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.1),
                      borderRadius:
                      BorderRadius.circular(10),
                      border: Border.all(
                          color: accent.withOpacity(0.3)),
                    ),
                    child: Text(serviceType,
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        )),
                  ),
                ],
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _emptyState(BuildContext context,
      IconData icon, String message) {
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              size: 64,
              color: txtMut.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(message,
              style: TextStyle(
                color: txtSec,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 8),
          Text('Your bookings will appear here',
              style: TextStyle(
                color: txtMut,
                fontSize: 13,
              )),
        ],
      ),
    );
  }
}