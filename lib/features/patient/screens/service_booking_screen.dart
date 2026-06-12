import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'dart:math';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../features/auth/services/auth_service.dart';
import 'patient_global_state.dart'; // <-- Added to update points instantly!

// ── Data model passed to this screen ─────────────────────
class ServiceBookingArgs {
  final String serviceType;
  final String serviceName;
  final String serviceDetail;
  final int    bookingFee;
  final String location;
  final String? slotDate;
  final String? slotTime;

  const ServiceBookingArgs({
    required this.serviceType,
    required this.serviceName,
    required this.serviceDetail,
    required this.bookingFee,
    required this.location,
    this.slotDate,
    this.slotTime,
  });
}

class ServiceBookingScreen extends StatefulWidget {
  final ServiceBookingArgs args;
  const ServiceBookingScreen(
      {super.key, required this.args});

  @override
  State<ServiceBookingScreen> createState() =>
      _ServiceBookingScreenState();
}

class _ServiceBookingScreenState
    extends State<ServiceBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late Razorpay _razorpay;
  bool _isLoading = false;

  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _ageCtrl     = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _gender     = 'Male';
  String _bloodGroup = 'O+';

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(
        Razorpay.EVENT_PAYMENT_SUCCESS,
        _onPaymentSuccess);
    _razorpay.on(
        Razorpay.EVENT_PAYMENT_ERROR,
        _onPaymentError);
    _razorpay.on(
        Razorpay.EVENT_EXTERNAL_WALLET,
        _onExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  // ── Calculate specific points based on service ────
  int _calculatePoints() {
    final type = widget.args.serviceType.toLowerCase();
    if (type.contains('ambulance')) {
      return 50;
    } else if (type.contains('cab')) {
      return 20;
    } else {
      // For Hospitals, Doctors, Labs, etc.
      return 10;
    }
  }

  // ── Payment success — saves to Firestore ──────────
  void _onPaymentSuccess(
      PaymentSuccessResponse response) {
    final bookingId =
        'BK-${Random().nextInt(900000) + 100000}';
    final pointsEarned = _calculatePoints();

    // Save booking to Firestore (AND pass the specific points)
    AuthService.saveBooking(
      bookingId:     bookingId,
      serviceType:   widget.args.serviceType,
      serviceName:   widget.args.serviceName,
      serviceDetail: widget.args.serviceDetail,
      amountPaid:    widget.args.bookingFee,
      paymentId:     response.paymentId ?? 'Unknown',
      patientName:   _nameCtrl.text,
      patientPhone:  _phoneCtrl.text,
      slotDate:      widget.args.slotDate,
      slotTime:      widget.args.slotTime,
      earnedPoints:  pointsEarned, // <-- Pass points to backend
    );

    // Update the UI instantly!
    globalPulseRewards.value += pointsEarned;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _BookingConfirmedScreen(
          args:         widget.args,
          bookingId:    bookingId,
          paymentId:    response.paymentId ?? 'Unknown',
          patientName:  _nameCtrl.text,
          patientPhone: _phoneCtrl.text,
        ),
      ),
    );
  }

  void _onPaymentError(PaymentFailureResponse r) {
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment failed: ${r.message}'),
        backgroundColor: AppColors.emergencyRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _onExternalWallet(ExternalWalletResponse r) {}

  void _proceedToPayment() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final options = {
      'key': 'rzp_test_SPedNnmK5tdvab',
      'amount': widget.args.bookingFee * 100,
      'name': 'PulseOne Booking',
      'description':
      '${widget.args.serviceType} · '
          '${widget.args.serviceName}',
      'prefill': {
        'name':    _nameCtrl.text,
        'contact': _phoneCtrl.text,
        'email':   _emailCtrl.text,
      },
      'theme': {'color': '#FF3B3B'},
      'notes': {
        'note1':
        'Non-refundable booking fee. '
            'Service charges apply separately.'
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Razorpay error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final args    = widget.args;
    final isDark  =
        Theme.of(context).brightness == Brightness.dark;

    final bg            = isDark ? context.bgDark    : AppColors.lBgDark;
    final cardBg        = isDark ? context.bgCard    : AppColors.lBgCard;
    final surfaceBg     = isDark ? context.bgSurface : AppColors.lBgSurface;
    final textPrimary   = isDark ? context.textPrimary   : AppColors.lTextPrimary;
    final textSecondary = isDark ? context.textSecondary : AppColors.lTextSecondary;
    final borderColor   = isDark ? const Color(0xFF2D3748) : AppColors.lCardBorder;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Book ${args.serviceType}',
            style: TextStyle(color: textPrimary)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // ── Service summary card ──────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.emergencyRed
                        .withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding:
                      const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.emergencyRed
                            .withOpacity(0.1),
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                      child: const Icon(
                          Icons
                              .medical_services_rounded,
                          color:
                          AppColors.emergencyRed,
                          size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(args.serviceName,
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 15,
                                fontWeight:
                                FontWeight.w800,
                              )),
                          Text(args.serviceDetail,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                              )),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Divider(color: borderColor),
                  const SizedBox(height: 8),
                  _summaryRow(
                      Icons.location_on_rounded,
                      'Location',
                      args.location,
                      AppColors.emergencyRed,
                      textSecondary,
                      textPrimary),
                  if (args.slotDate != null)
                    _summaryRow(
                        Icons.calendar_today_rounded,
                        'Date',
                        args.slotDate!,
                        AppColors.medicalBlue,
                        textSecondary,
                        textPrimary),
                  if (args.slotTime != null)
                    _summaryRow(
                        Icons.access_time_rounded,
                        'Time',
                        args.slotTime!,
                        AppColors.accentGreen,
                        textSecondary,
                        textPrimary),
                  _summaryRow(
                      Icons.currency_rupee_rounded,
                      'Booking Fee',
                      '₹${args.bookingFee} (non-refundable)',
                      AppColors.accentAmber,
                      textSecondary,
                      textPrimary),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Non-refundable notice ─────────────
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
                    Icons.info_outline_rounded,
                    color: AppColors.accentAmber,
                    size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'A booking fee of ₹${args.bookingFee}'
                        ' is charged to confirm your slot.'
                        ' This is non-refundable.',
                    style: const TextStyle(
                      color: AppColors.accentAmber,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 24),

            // ── Patient details ───────────────────
            _sectionLabel(
                'Patient Details', textSecondary),
            const SizedBox(height: 12),

            _field('Full Name',
                Icons.person_outline_rounded,
                _nameCtrl, surfaceBg, borderColor,
                textPrimary,
                validator: (v) =>
                v!.trim().isEmpty
                    ? 'Required'
                    : null),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                flex: 2,
                child: _field(
                    'Phone Number',
                    Icons.phone_outlined,
                    _phoneCtrl,
                    surfaceBg,
                    borderColor,
                    textPrimary,
                    keyboardType:
                    TextInputType.phone,
                    validator: (v) =>
                    v!.length < 10
                        ? 'Invalid number'
                        : null),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                    'Age',
                    Icons.cake_outlined,
                    _ageCtrl,
                    surfaceBg,
                    borderColor,
                    textPrimary,
                    keyboardType:
                    TextInputType.number,
                    validator: (v) =>
                    v!.trim().isEmpty
                        ? 'Required'
                        : null),
              ),
            ]),
            const SizedBox(height: 12),

            _field('Email Address',
                Icons.email_outlined, _emailCtrl,
                surfaceBg, borderColor, textPrimary,
                keyboardType:
                TextInputType.emailAddress,
                validator: (v) =>
                v!.isNotEmpty && !v.contains('@')
                    ? 'Invalid email'
                    : null),
            const SizedBox(height: 12),

            _field('Home Address',
                Icons.home_outlined, _addressCtrl,
                surfaceBg, borderColor, textPrimary,
                validator: (v) =>
                v!.trim().isEmpty
                    ? 'Required'
                    : null),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                child: _dropdown<String>(
                  'Gender',
                  _gender,
                  ['Male', 'Female', 'Other'],
                      (v) => setState(() => _gender = v!),
                  surfaceBg,
                  borderColor,
                  textPrimary,
                  textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _dropdown<String>(
                  'Blood Group',
                  _bloodGroup,
                  ['A+','A-','B+','B-',
                    'O+','O-','AB+','AB-'],
                      (v) =>
                      setState(() => _bloodGroup = v!),
                  surfaceBg,
                  borderColor,
                  textPrimary,
                  textSecondary,
                ),
              ),
            ]),

            const SizedBox(height: 32),

            // ── Pay button ────────────────────────
            _isLoading
                ? const Center(
                child: CircularProgressIndicator(
                    color: AppColors.emergencyRed))
                : Container(
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.circular(14),
                gradient: const LinearGradient(
                    colors:
                    AppColors.emergencyGradient),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emergencyRed
                        .withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _proceedToPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          14)),
                  padding:
                  const EdgeInsets.symmetric(
                      vertical: 16),
                ),
                child: Text(
                  'Pay ₹${args.bookingFee} '
                      '& Confirm Booking',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            Center(
              child: Text(
                'By proceeding you agree to our '
                    'booking & cancellation policy.',
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────

  Widget _summaryRow(
      IconData icon, String label, String value,
      Color iconColor, Color labelColor,
      Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(icon, color: iconColor, size: 14),
        const SizedBox(width: 8),
        Text('$label: ',
            style: TextStyle(
                color: labelColor, fontSize: 12)),
        Expanded(
          child: Text(value,
              style: TextStyle(
                color: valueColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }

  Widget _sectionLabel(String text, Color color) =>
      Text(text,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ));

  Widget _field(
      String label, IconData icon,
      TextEditingController ctrl,
      Color fillColor, Color borderColor,
      Color textColor, {
        TextInputType keyboardType =
            TextInputType.text,
        String? Function(String?)? validator,
      }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            BorderSide(color: borderColor)),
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
      validator: validator ??
              (v) => v!.trim().isEmpty ? 'Required' : null,
    );
  }

  Widget _dropdown<T>(
      String label, T value, List<T> items,
      void Function(T?) onChanged,
      Color fillColor, Color borderColor,
      Color textColor, Color labelColor) {
    return DropdownButtonFormField<T>(
      value: value,
      onChanged: onChanged,
      dropdownColor: fillColor,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: labelColor),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            BorderSide(color: borderColor)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.medicalBlue,
                width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),
      items: items
          .map((i) => DropdownMenuItem(
          value: i,
          child: Text(i.toString(),
              style: TextStyle(color: textColor))))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Booking confirmed screen
// ─────────────────────────────────────────────────────────
class _BookingConfirmedScreen extends StatelessWidget {
  final ServiceBookingArgs args;
  final String bookingId;
  final String paymentId;
  final String patientName;
  final String patientPhone;

  const _BookingConfirmedScreen({
    required this.args,
    required this.bookingId,
    required this.paymentId,
    required this.patientName,
    required this.patientPhone,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;
    final bg            = isDark ? context.bgDark  : AppColors.lBgDark;
    final cardBg        = isDark ? context.bgCard  : AppColors.lBgCard;
    final textPrimary   = isDark ? context.textPrimary   : AppColors.lTextPrimary;
    final textSecondary = isDark ? context.textSecondary : AppColors.lTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        automaticallyImplyLeading: false,
        title: Text('Booking Confirmed',
            style: TextStyle(color: textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 16),

          // ── Success icon ────────────────────────
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color:
              AppColors.accentGreen.withOpacity(0.12),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentGreen
                      .withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accentGreen,
                size: 80),
          ),

          const SizedBox(height: 24),

          Text('Booking Confirmed!',
              style: TextStyle(
                color: textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              )),
          const SizedBox(height: 6),
          Text(
            'Your slot has been reserved. '
                'Please arrive on time.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: textSecondary, fontSize: 14),
          ),

          const SizedBox(height: 28),

          // ── Details card ────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.accentGreen
                      .withOpacity(0.25)),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text('Booking Details',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 14),
                _detailRow('Booking ID', bookingId,
                    AppColors.medicalBlue,
                    textSecondary, textPrimary),
                _detailRow('Payment ID', paymentId,
                    AppColors.accentPurple,
                    textSecondary, textPrimary),
                _detailRow('Service',
                    args.serviceType,
                    AppColors.accentAmber,
                    textSecondary, textPrimary),
                _detailRow('Provider',
                    args.serviceName,
                    AppColors.emergencyRed,
                    textSecondary, textPrimary),
                _detailRow('Detail',
                    args.serviceDetail,
                    AppColors.accentGreen,
                    textSecondary, textPrimary),
                _detailRow('Patient', patientName,
                    AppColors.medicalBlue,
                    textSecondary, textPrimary),
                _detailRow('Contact', patientPhone,
                    AppColors.accentGreen,
                    textSecondary, textPrimary),
                if (args.slotDate != null)
                  _detailRow('Date', args.slotDate!,
                      AppColors.accentAmber,
                      textSecondary, textPrimary),
                if (args.slotTime != null)
                  _detailRow('Time', args.slotTime!,
                      AppColors.accentGreen,
                      textSecondary, textPrimary),
                const Divider(
                    color: Color(0xFF2D3748),
                    height: 20),
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Booking Fee Paid',
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 13,
                        )),
                    Text('₹${args.bookingFee}',
                        style: const TextStyle(
                          color: AppColors.accentGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        )),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ── Return button ───────────────────────
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.circular(14),
                gradient: const LinearGradient(
                    colors: AppColors.greenGradient),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGreen
                        .withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                icon: const Icon(
                    Icons.home_rounded, size: 20),
                label:
                const Text('Return to Dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 15),
                ),
                onPressed: () =>
                    Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/patient_home',
                            (route) => false),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _detailRow(
      String label, String value, Color color,
      Color labelColor, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: labelColor, fontSize: 13)),
          Flexible(
            child: Text(value,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}