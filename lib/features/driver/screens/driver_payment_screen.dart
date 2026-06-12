import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class DriverPaymentScreen extends StatefulWidget {
  final VoidCallback onSaved;
  const DriverPaymentScreen(
      {super.key, required this.onSaved});
  @override
  State<DriverPaymentScreen> createState() =>
      _DriverPaymentScreenState();
}

class _DriverPaymentScreenState
    extends State<DriverPaymentScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _upiCtrl    = TextEditingController();
  final _bankCtrl   = TextEditingController();
  final _accCtrl    = TextEditingController();
  final _ifscCtrl   = TextEditingController();
  final _nameCtrl   = TextEditingController();
  bool  _saving     = false;
  bool  _useUpi     = true;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  void dispose() {
    _upiCtrl.dispose();
    _bankCtrl.dispose();
    _accCtrl.dispose();
    _ifscCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('drivers')
        .doc(uid)
        .get();
    if (doc.exists && mounted) {
      final d = doc.data()!;
      _upiCtrl.text  = d['paymentUpi']       ?? '';
      _bankCtrl.text = d['paymentBank']      ?? '';
      _accCtrl.text  = d['paymentAccountNo'] ?? '';
      _ifscCtrl.text = d['paymentIfsc']      ?? '';
      _nameCtrl.text = d['paymentAccName']   ?? '';
    }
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
          .collection('drivers')
          .doc(uid)
          .update({
        'paymentUpi':          _upiCtrl.text.trim(),
        'paymentBank':         _bankCtrl.text.trim(),
        'paymentAccountNo':    _accCtrl.text.trim(),
        'paymentIfsc':
        _ifscCtrl.text.trim().toUpperCase(),
        'paymentAccName':      _nameCtrl.text.trim(),
        'paymentDetailsAdded': true,
      });

      widget.onSaved();

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(
          content:
          Text('Payment details saved!'),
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
        content: Text('Error: $e'),
        backgroundColor: AppColors.emergencyRed,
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
              margin:
              const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppColors.accentAmber
                    .withOpacity(0.08),
                borderRadius:
                BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.accentAmber
                        .withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.accentAmber,
                    size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Payment details are required '
                        'before you can go online and '
                        'receive ride requests.',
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
                      setState(() => _useUpi = true),
                  child: AnimatedContainer(
                    duration: const Duration(
                        milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 12),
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
                            : context.cardBorder,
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
                      Text('UPI',
                          style: TextStyle(
                            color: _useUpi
                                ? AppColors.accentGreen
                                : context.textMuted,
                            fontWeight:
                            FontWeight.w700,
                          )),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _useUpi = false),
                  child: AnimatedContainer(
                    duration: const Duration(
                        milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 12),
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
                            : context.cardBorder,
                        width: !_useUpi ? 1.5 : 1,
                      ),
                    ),
                    child: Column(children: [
                      Icon(Icons.account_balance_rounded,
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
                          )),
                    ]),
                  ),
                ),
              ),
            ]),

            const SizedBox(height: 24),

            if (_useUpi) ...[
              _sectionLabel('UPI Details', txtSec),
              const SizedBox(height: 12),
              _field(
                'UPI ID',
                Icons.qr_code_rounded,
                _upiCtrl,
                surface,
                border,
                txtPri,
                hint: 'yourname@upi',
                validator: (v) =>
                _useUpi && (v == null ||
                    v.trim().isEmpty)
                    ? 'UPI ID required'
                    : null,
              ),
            ] else ...[
              _sectionLabel(
                  'Bank Account Details', txtSec),
              const SizedBox(height: 12),
              _field(
                'Account Holder Name',
                Icons.person_outline_rounded,
                _nameCtrl,
                surface,
                border,
                txtPri,
                validator: (v) =>
                !_useUpi &&
                    (v == null ||
                        v.trim().isEmpty)
                    ? 'Required'
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                'Bank Name',
                Icons.account_balance_rounded,
                _bankCtrl,
                surface,
                border,
                txtPri,
                hint: 'e.g. State Bank of India',
                validator: (v) =>
                !_useUpi &&
                    (v == null ||
                        v.trim().isEmpty)
                    ? 'Required'
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                'Account Number',
                Icons.credit_card_rounded,
                _accCtrl,
                surface,
                border,
                txtPri,
                keyboard: TextInputType.number,
                validator: (v) =>
                !_useUpi &&
                    (v == null ||
                        v.trim().length < 9)
                    ? 'Invalid account number'
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                'IFSC Code',
                Icons.code_rounded,
                _ifscCtrl,
                surface,
                border,
                txtPri,
                hint: 'e.g. SBIN0001234',
                validator: (v) =>
                !_useUpi &&
                    (v == null ||
                        v.trim().length < 11)
                    ? 'Invalid IFSC'
                    : null,
              ),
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
                    : const Text('Save Payment Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String t, Color c) => Text(t,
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
      style: TextStyle(color: textColor, fontSize: 15),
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