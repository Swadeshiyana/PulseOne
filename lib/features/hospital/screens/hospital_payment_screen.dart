import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class HospitalPaymentScreen extends StatefulWidget {
  final VoidCallback onSaved;
  const HospitalPaymentScreen(
      {super.key, required this.onSaved});
  @override
  State<HospitalPaymentScreen> createState() =>
      _HospitalPaymentScreenState();
}

class _HospitalPaymentScreenState
    extends State<HospitalPaymentScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _bankCtrl  = TextEditingController();
  final _accCtrl   = TextEditingController();
  final _ifscCtrl  = TextEditingController();
  final _nameCtrl  = TextEditingController();
  final _upiCtrl   = TextEditingController();
  bool  _saving    = false;
  bool  _useUpi    = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  void dispose() {
    _bankCtrl.dispose();
    _accCtrl.dispose();
    _ifscCtrl.dispose();
    _nameCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('hospitals')
          .doc(uid)
          .get();
      if (doc.exists && mounted) {
        final d = doc.data()!;
        _bankCtrl.text = d['paymentBank']      ?? '';
        _accCtrl.text  = d['paymentAccountNo'] ?? '';
        _ifscCtrl.text = d['paymentIfsc']      ?? '';
        _nameCtrl.text = d['paymentAccName']   ?? '';
        _upiCtrl.text  = d['paymentUpi']       ?? '';
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _saving = false);
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('hospitals')
          .doc(uid)
          .update({
        'paymentBank':         _bankCtrl.text.trim(),
        'paymentAccountNo':    _accCtrl.text.trim(),
        'paymentIfsc':
        _ifscCtrl.text.trim().toUpperCase(),
        'paymentAccName':      _nameCtrl.text.trim(),
        'paymentUpi':          _upiCtrl.text.trim(),
        'paymentDetailsAdded': true,
      });

      widget.onSaved();

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(
          content: Text('Payment details saved!'),
          backgroundColor: AppColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                  Radius.circular(12))),
          margin: EdgeInsets.all(16),
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(
        content: Text('Error saving: $e'),
        backgroundColor: AppColors.emergencyRed,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
                Radius.circular(12))),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final border  = context.cardBorder;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Payment Details',
            style: TextStyle(color: txtPri)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // Info banner
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppColors.medicalBlue
                    .withOpacity(0.08),
                borderRadius:
                BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.medicalBlue
                        .withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(
                    Icons.account_balance_rounded,
                    color: AppColors.medicalBlue,
                    size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hospital payment details are '
                        'required to receive payment '
                        'for bed bookings and services.',
                    style: TextStyle(
                      color: txtSec,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ]),
            ),

            // UPI / Bank toggle
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _useUpi = false),
                  child: AnimatedContainer(
                    duration: const Duration(
                        milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14),
                    decoration: BoxDecoration(
                      color: !_useUpi
                          ? AppColors.medicalBlue
                          .withOpacity(0.15)
                          : surface,
                      borderRadius:
                      BorderRadius.circular(12),
                      border: Border.all(
                        color: !_useUpi
                            ? AppColors.medicalBlue
                            : border,
                        width: !_useUpi ? 1.5 : 1,
                      ),
                    ),
                    child: Column(children: [
                      Icon(
                          Icons
                              .account_balance_rounded,
                          color: !_useUpi
                              ? AppColors.medicalBlue
                              : context.textMuted,
                          size: 24),
                      const SizedBox(height: 4),
                      Text('Bank Account',
                          style: TextStyle(
                            color: !_useUpi
                                ? AppColors.medicalBlue
                                : context.textMuted,
                            fontWeight:
                            FontWeight.w700,
                            fontSize: 12,
                          )),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _useUpi = true),
                  child: AnimatedContainer(
                    duration: const Duration(
                        milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14),
                    decoration: BoxDecoration(
                      color: _useUpi
                          ? AppColors.accentGreen
                          .withOpacity(0.15)
                          : surface,
                      borderRadius:
                      BorderRadius.circular(12),
                      border: Border.all(
                        color: _useUpi
                            ? AppColors.accentGreen
                            : border,
                        width: _useUpi ? 1.5 : 1,
                      ),
                    ),
                    child: Column(children: [
                      Icon(Icons.qr_code_rounded,
                          color: _useUpi
                              ? AppColors.accentGreen
                              : context.textMuted,
                          size: 24),
                      const SizedBox(height: 4),
                      Text('UPI ID',
                          style: TextStyle(
                            color: _useUpi
                                ? AppColors.accentGreen
                                : context.textMuted,
                            fontWeight:
                            FontWeight.w700,
                            fontSize: 12,
                          )),
                    ]),
                  ),
                ),
              ),
            ]),

            const SizedBox(height: 24),

            if (!_useUpi) ...[
              _label('Bank Account Details', txtSec),
              const SizedBox(height: 12),
              _field('Account Holder Name',
                  Icons.person_outline_rounded,
                  _nameCtrl, surface, border, txtPri,
                  validator: (v) =>
                  !_useUpi &&
                      (v == null ||
                          v.trim().isEmpty)
                      ? 'Required'
                      : null),
              const SizedBox(height: 12),
              _field('Bank Name',
                  Icons.account_balance_rounded,
                  _bankCtrl, surface, border, txtPri,
                  hint: 'e.g. State Bank of India',
                  validator: (v) =>
                  !_useUpi &&
                      (v == null ||
                          v.trim().isEmpty)
                      ? 'Required'
                      : null),
              const SizedBox(height: 12),
              _field('Account Number',
                  Icons.credit_card_rounded,
                  _accCtrl, surface, border, txtPri,
                  keyboard: TextInputType.number,
                  validator: (v) =>
                  !_useUpi &&
                      (v == null ||
                          v.trim().length < 9)
                      ? 'Invalid account number'
                      : null),
              const SizedBox(height: 12),
              _field('IFSC Code',
                  Icons.code_rounded, _ifscCtrl,
                  surface, border, txtPri,
                  hint: 'e.g. SBIN0001234',
                  validator: (v) =>
                  !_useUpi &&
                      (v == null ||
                          v.trim().length <
                              11)
                      ? 'Invalid IFSC (11 chars)'
                      : null),
            ] else ...[
              _label('UPI Details', txtSec),
              const SizedBox(height: 12),
              _field('UPI ID', Icons.qr_code_rounded,
                  _upiCtrl, surface, border, txtPri,
                  hint: 'hospital@upi',
                  validator: (v) =>
                  _useUpi &&
                      (v == null ||
                          v.trim().isEmpty)
                      ? 'UPI ID required'
                      : null),
            ],

            const SizedBox(height: 32),

            Container(
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.circular(14),
                gradient: const LinearGradient(
                    colors:
                    AppColors.emergencyGradient),
              ),
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 16),
                ),
                child: _saving
                    ? const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2)
                    : const Text(
                    'Save Payment Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    )),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _label(String t, Color c) => Text(t,
      style: TextStyle(
        color: c,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ));

  Widget _field(
      String label,
      IconData icon,
      TextEditingController ctrl,
      Color fill,
      Color borderCol,
      Color textColor, {
        String? hint,
        TextInputType keyboard = TextInputType.text,
        String? Function(String?)? validator,
      }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      style:
      TextStyle(color: textColor, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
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
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.emergencyRed)),
      ),
      validator: validator,
    );
  }
}