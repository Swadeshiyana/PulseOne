import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'driver_payment_screen.dart';

class DriverProfileScreen extends StatefulWidget {
  final String   driverId;
  final bool     isAmbulance;
  final VoidCallback onProfileUpdated;
  const DriverProfileScreen({
    super.key,
    required this.driverId,
    required this.isAmbulance,
    required this.onProfileUpdated,
  });
  @override
  State<DriverProfileScreen> createState() =>
      _DriverProfileScreenState();
}

class _DriverProfileScreenState
    extends State<DriverProfileScreen> {
  Map<String, dynamic> _data = {};
  bool _loading = true;

  final Color _accent = AppColors.medicalBlue;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('drivers')
          .doc(uid)
          .get();
      if (doc.exists && mounted) {
        setState(() {
          _data    = doc.data()!;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    final Color accent = widget.isAmbulance
        ? AppColors.emergencyRed
        : AppColors.accentAmber;

    if (_loading) {
      return Center(
          child: CircularProgressIndicator(
              color: accent));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [

        // ── Avatar + name ────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: accent.withOpacity(0.2)),
          ),
          child: Column(children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: surface,
              child: Text(
                (_data['name'] as String? ?? 'D')
                    .isNotEmpty
                    ? (_data['name'] as String)[0]
                    .toUpperCase()
                    : 'D',
                style: TextStyle(
                  color: accent,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _data['name'] ?? 'Driver',
              style: TextStyle(
                color: txtPri,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.12),
                borderRadius:
                BorderRadius.circular(20),
              ),
              child: Text(
                widget.driverId,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 16),

        // ── Personal details ─────────────────────
        _section(context, 'Personal Details', [
          _infoRow(context, Icons.phone_rounded,
              'Phone', _data['phone'] ?? '—'),
          _infoRow(context, Icons.email_rounded,
              'Email', _data['email'] ?? '—'),
          _infoRow(context, Icons.home_rounded,
              'Address', _data['address'] ?? '—'),
        ], accent),

        const SizedBox(height: 12),

        // ── Vehicle details ──────────────────────
        _section(context, 'Vehicle Details', [
          _infoRow(
              context,
              widget.isAmbulance
                  ? Icons.emergency_rounded
                  : Icons.local_taxi_rounded,
              'Vehicle Type',
              _data['vehicleType'] ?? '—'),
          _infoRow(context,
              Icons.directions_car_rounded,
              'Reg. Number',
              _data['vehicleNumber'] ?? '—'),
        ], accent),

        const SizedBox(height: 12),

        // ── Payment details ──────────────────────
        _section(
            context,
            'Payment Details',
            [
              if (_data['paymentDetailsAdded'] ==
                  true) ...[
                if ((_data['paymentUpi'] as String? ??
                    '')
                    .isNotEmpty)
                  _infoRow(context,
                      Icons.qr_code_rounded,
                      'UPI ID',
                      _data['paymentUpi'] ?? '—'),
                if ((_data['paymentBank'] as String? ??
                    '')
                    .isNotEmpty)
                  _infoRow(
                      context,
                      Icons.account_balance_rounded,
                      'Bank',
                      _data['paymentBank'] ?? '—'),
                if ((_data['paymentAccountNo']
                as String? ??
                    '')
                    .isNotEmpty)
                  _infoRow(
                      context,
                      Icons.credit_card_rounded,
                      'Account No.',
                      _data['paymentAccountNo'] ??
                          '—'),
                if ((_data['paymentIfsc']
                as String? ??
                    '')
                    .isNotEmpty)
                  _infoRow(context,
                      Icons.code_rounded, 'IFSC',
                      _data['paymentIfsc'] ?? '—'),
              ] else
                Padding(
                  padding:
                  const EdgeInsets.symmetric(
                      vertical: 8),
                  child: Text(
                    'No payment details added yet.',
                    style: TextStyle(
                        color: txtMut,
                        fontSize: 13),
                  ),
                ),
            ],
            accent,
            action: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DriverPaymentScreen(
                        onSaved: _load,
                      ),
                ),
              ),
              icon: Icon(Icons.edit_rounded,
                  color: accent, size: 14),
              label: Text('Edit',
                  style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700)),
            )),

        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _section(
      BuildContext context,
      String title,
      List<Widget> children,
      Color accent, {
        Widget? action,
      }) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: accent.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(title,
                style: TextStyle(
                  color: txtPri,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                )),
            const Spacer(),
            if (action != null) action,
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon,
      String label, String value) {
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, color: txtMut, size: 16),
        const SizedBox(width: 10),
        Text('$label: ',
            style: TextStyle(
                color: txtMut, fontSize: 12)),
        Expanded(
          child: Text(value,
              style: TextStyle(
                color: txtSec,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }
}