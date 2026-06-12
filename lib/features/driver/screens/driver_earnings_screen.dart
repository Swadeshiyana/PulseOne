import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class DriverEarningsScreen extends StatefulWidget {
  final bool isAmbulance;
  const DriverEarningsScreen(
      {super.key, required this.isAmbulance});
  @override
  State<DriverEarningsScreen> createState() =>
      _DriverEarningsScreenState();
}

class _DriverEarningsScreenState
    extends State<DriverEarningsScreen> {
  List<Map<String, dynamic>> _trips = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final snap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('driverId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();
      if (mounted) {
        setState(() {
          _trips = snap.docs
              .map((d) => d.data())
              .toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  int get _totalEarnings => _trips.fold<int>(
      0, (s, t) => s + ((t['amountPaid'] ?? 0) as int));

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    final Color accent = widget.isAmbulance
        ? AppColors.emergencyRed
        : AppColors.accentAmber;

    return _loading
        ? Center(
        child: CircularProgressIndicator(
            color: accent))
        : SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [

        // ── Summary card ───────────────────
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isAmbulance
                  ? AppColors.emergencyGradient
                  : AppColors.amberGradient,
            ),
            borderRadius:
            BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(children: [
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text('Total Earnings',
                    style: TextStyle(
                      color: widget.isAmbulance
                          ? Colors.white70
                          : Colors.black54,
                      fontSize: 13,
                    )),
                Text(
                  '₹$_totalEarnings',
                  style: TextStyle(
                    color: widget.isAmbulance
                        ? Colors.white
                        : Colors.black87,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.end,
              children: [
                Text('Total Trips',
                    style: TextStyle(
                      color: widget.isAmbulance
                          ? Colors.white70
                          : Colors.black54,
                      fontSize: 13,
                    )),
                Text('${_trips.length}',
                    style: TextStyle(
                      color: widget.isAmbulance
                          ? Colors.white
                          : Colors.black87,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    )),
              ],
            ),
          ]),
        ),

        const SizedBox(height: 20),

        if (_trips.isEmpty)
          Center(
            child: Column(
              children: [
                const SizedBox(height: 40),
                Icon(
                    Icons.receipt_long_rounded,
                    size: 56,
                    color: txtMut
                        .withOpacity(0.4)),
                const SizedBox(height: 16),
                Text('No trips yet',
                    style: TextStyle(
                        color: txtSec,
                        fontSize: 16,
                        fontWeight:
                        FontWeight.w600)),
                const SizedBox(height: 8),
                Text(
                    'Completed trips will appear here',
                    style: TextStyle(
                        color: txtMut,
                        fontSize: 13)),
              ],
            ),
          )
        else
          ...(_trips.map((t) =>
              _tripCard(context, t, accent))),
      ]),
    );
  }

  Widget _tripCard(BuildContext context,
      Map<String, dynamic> t, Color accent) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: accent.withOpacity(0.2)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.isAmbulance
                ? Icons.emergency_rounded
                : Icons.local_taxi_rounded,
            color: accent,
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
                t['patientName'] ??
                    t['serviceName'] ??
                    'Trip',
                style: TextStyle(
                  color: txtPri,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                t['bookingId'] ?? '',
                style: TextStyle(
                    color: txtMut, fontSize: 11),
              ),
            ],
          ),
        ),
        Text(
          '₹${t['amountPaid'] ?? 0}',
          style: TextStyle(
            color: accent,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ]),
    );
  }
}