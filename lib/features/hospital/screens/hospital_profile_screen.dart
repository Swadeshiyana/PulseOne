import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'hospital_payment_screen.dart';

class HospitalProfileScreen extends StatefulWidget {
  final String hospitalId;
  final VoidCallback onProfileUpdated;
  const HospitalProfileScreen({
    super.key,
    required this.hospitalId,
    required this.onProfileUpdated,
  });
  @override
  State<HospitalProfileScreen> createState() =>
      _HospitalProfileScreenState();
}

class _HospitalProfileScreenState
    extends State<HospitalProfileScreen> {
  Map<String, dynamic> _data = {};
  bool _loading = true;
  bool _editing = false;

  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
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
          _data    = d;
          _loading = false;
        });
        _nameCtrl.text    = d['name']    ?? '';
        _phoneCtrl.text   = d['phone']   ?? '';
        _emailCtrl.text   = d['email']   ?? '';
        _addressCtrl.text = d['address'] ?? '';
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveEdit() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection('hospitals')
          .doc(uid)
          .update({
        'name':    _nameCtrl.text.trim(),
        'phone':   _phoneCtrl.text.trim(),
        'email':   _emailCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
      });
      await _load();
      widget.onProfileUpdated();
      if (mounted) {
        setState(() {
          _editing = false;
          _saving  = false;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(
          content: Text('Profile updated!'),
          backgroundColor: AppColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                  Radius.circular(12))),
          margin: EdgeInsets.all(16),
        ));
      }
    } catch (e) {
      setState(() => _saving = false);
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
    final border  = context.cardBorder;

    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(
              color: AppColors.medicalBlue));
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
                color: AppColors.medicalBlue
                    .withOpacity(0.2)),
          ),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.medicalBlue
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                  Icons.local_hospital_rounded,
                  color: AppColors.medicalBlue,
                  size: 40),
            ),
            const SizedBox(height: 12),
            Text(
              _data['name'] ?? 'Hospital',
              style: TextStyle(
                color: txtPri,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.medicalBlue
                    .withOpacity(0.12),
                borderRadius:
                BorderRadius.circular(20),
              ),
              child: Text(
                widget.hospitalId,
                style: const TextStyle(
                  color: AppColors.medicalBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 16),

        // ── Details section ──────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: AppColors.medicalBlue
                    .withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('Hospital Details',
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    )),
                const Spacer(),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _editing = !_editing),
                  icon: Icon(
                    _editing
                        ? Icons.close_rounded
                        : Icons.edit_rounded,
                    size: 14,
                    color: AppColors.medicalBlue,
                  ),
                  label: Text(
                    _editing ? 'Cancel' : 'Edit',
                    style: const TextStyle(
                        color: AppColors.medicalBlue,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ]),
              const SizedBox(height: 12),

              if (!_editing) ...[
                _infoRow(context,
                    Icons.local_hospital_rounded,
                    'Hospital Name',
                    _data['name'] ?? '—'),
                _infoRow(context,
                    Icons.phone_rounded, 'Phone',
                    _data['phone'] ?? '—'),
                _infoRow(context,
                    Icons.email_rounded, 'Email',
                    _data['email'] ?? '—'),
                _infoRow(context,
                    Icons.location_on_rounded,
                    'Address',
                    _data['address'] ?? '—'),
              ] else ...[
                _editField(context, 'Hospital Name',
                    Icons.local_hospital_rounded,
                    _nameCtrl, surface, border,
                    txtPri),
                const SizedBox(height: 12),
                _editField(context, 'Phone',
                    Icons.phone_rounded,
                    _phoneCtrl, surface, border,
                    txtPri,
                    keyboard:
                    TextInputType.phone),
                const SizedBox(height: 12),
                _editField(context, 'Email',
                    Icons.email_rounded,
                    _emailCtrl, surface, border,
                    txtPri,
                    keyboard:
                    TextInputType.emailAddress),
                const SizedBox(height: 12),
                _editField(context, 'Address',
                    Icons.location_on_rounded,
                    _addressCtrl, surface, border,
                    txtPri),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(12),
                    gradient: const LinearGradient(
                        colors: AppColors
                            .emergencyGradient),
                  ),
                  child: ElevatedButton(
                    onPressed:
                    _saving ? null : _saveEdit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(
                          double.infinity, 48),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              12)),
                    ),
                    child: _saving
                        ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2)
                        : const Text('Save Changes',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                            FontWeight.w800)),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Payment details ──────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: AppColors.accentGreen
                    .withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('Payment Details',
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    )),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          HospitalPaymentScreen(
                            onSaved: _load,
                          ),
                    ),
                  ),
                  icon: const Icon(
                      Icons.edit_rounded,
                      size: 14,
                      color: AppColors.accentGreen),
                  label: const Text('Edit',
                      style: TextStyle(
                          color: AppColors.accentGreen,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),

              if (_data['paymentDetailsAdded'] ==
                  true) ...[
                if ((_data['paymentBank']
                as String? ??
                    '')
                    .isNotEmpty) ...[
                  _infoRow(
                      context,
                      Icons.account_balance_rounded,
                      'Bank',
                      _data['paymentBank'] ?? '—'),
                  _infoRow(
                      context,
                      Icons.credit_card_rounded,
                      'Account No.',
                      _data['paymentAccountNo'] ??
                          '—'),
                  _infoRow(context,
                      Icons.code_rounded, 'IFSC',
                      _data['paymentIfsc'] ?? '—'),
                  _infoRow(
                      context,
                      Icons.person_outline_rounded,
                      'Account Name',
                      _data['paymentAccName'] ??
                          '—'),
                ],
                if ((_data['paymentUpi']
                as String? ??
                    '')
                    .isNotEmpty)
                  _infoRow(context,
                      Icons.qr_code_rounded,
                      'UPI ID',
                      _data['paymentUpi'] ?? '—'),
              ] else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber
                        .withOpacity(0.08),
                    borderRadius:
                    BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.accentAmber
                            .withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.accentAmber,
                        size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Payment details not added yet.',
                      style: TextStyle(
                          color: txtSec,
                          fontSize: 12),
                    ),
                  ]),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Stats section ────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: AppColors.accentPurple
                    .withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text('Hospital Stats',
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  )),
              const SizedBox(height: 14),
              Row(children: [
                _statChip(
                    context,
                    Icons.bed_rounded,
                    '${(_data['generalBeds'] ?? 0) + (_data['icuBeds'] ?? 0) + (_data['emergencyBeds'] ?? 0) + (_data['maternityBeds'] ?? 0)}',
                    'Total Beds',
                    AppColors.medicalBlue),
                const SizedBox(width: 10),
                _statChip(
                    context,
                    Icons.monitor_heart_rounded,
                    '${_data['icuBeds'] ?? 0}',
                    'ICU Beds',
                    AppColors.emergencyRed),
                const SizedBox(width: 10),
                _statChip(
                    context,
                    Icons.emergency_rounded,
                    '${_data['emergencyBeds'] ?? 0}',
                    'Emergency',
                    AppColors.accentAmber),
              ]),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon,
      String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon,
            color: context.textMuted, size: 16),
        const SizedBox(width: 10),
        Text('$label: ',
            style: TextStyle(
                color: context.textMuted,
                fontSize: 12)),
        Expanded(
          child: Text(value,
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }

  Widget _editField(
      BuildContext context,
      String label,
      IconData icon,
      TextEditingController ctrl,
      Color fill,
      Color borderCol,
      Color textColor, {
        TextInputType keyboard = TextInputType.text,
      }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: fill,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            BorderSide(color: borderCol)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            BorderSide(color: borderCol)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.medicalBlue,
                width: 1.5)),
      ),
    );
  }

  Widget _statChip(
      BuildContext context,
      IconData icon,
      String value,
      String label,
      Color color,
      ) {
    final card   = context.bgCard;
    final txtMut = context.textMuted;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: context.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              )),
          Text(label,
              style: TextStyle(
                color: txtMut,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}