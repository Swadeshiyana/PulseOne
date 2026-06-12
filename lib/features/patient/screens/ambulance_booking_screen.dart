import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'dart:math';
import 'patient_global_state.dart';
import 'booking_success_screen.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../features/auth/services/auth_service.dart';

class AmbulanceBookingScreen extends StatefulWidget {
  final String hospitalName;
  final String distance; // e.g., "5.2 km" or "12.5"
  const AmbulanceBookingScreen({
    super.key,
    required this.hospitalName,
    required this.distance,
  });
  @override
  State<AmbulanceBookingScreen> createState() =>
      _AmbulanceBookingScreenState();
}

class _AmbulanceBookingScreenState
    extends State<AmbulanceBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late Razorpay _razorpay;

  String name               = '';
  String phone              = '';
  String age                = '';
  String problemType        = 'Normal';
  bool   isPregnancyRelated = false;
  int    selectedAmbulanceIndex = -1;

  // ── Dynamic Pricing Data ──
  final List<Map<String, dynamic>> ambulanceTypes = [
    {
      'type': 'Basic Life Support (BLS)',
      'facilities': 'Oxygen, BP Monitor, Stretcher, First Aid',
      'basePrice': 500, // Base dispatch fee
      'perKmRate': 40,  // ₹40 per km
      'accent': AppColors.medicalBlue,
      'bg': const Color(0xFF0D2137),
    },
    {
      'type': 'Advanced Life Support (ALS)',
      'facilities': 'Ventilator, ECG, Defibrillator, Paramedic',
      'basePrice': 1500,
      'perKmRate': 80,
      'accent': AppColors.emergencyRed,
      'bg': const Color(0xFF1A0505),
    },
    {
      'type': 'Maternity / Neonatal',
      'facilities': 'Incubator, Fetal Monitor, Specialized Nurse',
      'basePrice': 2000,
      'perKmRate': 100,
      'accent': const Color(0xFFEC407A),
      'bg': const Color(0xFF1A0510),
    },
  ];

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  // ── Calculate dynamic price based on distance ──
  int _calculatePrice(int index) {
    if (index == -1) return 0;

    // 1. Clean the distance string (remove "km", spaces, etc.)
    final cleanString = widget.distance.replaceAll(RegExp(r'[^\d.]'), '');

    // 2. Parse to double (fallback to 5.0 km if something goes wrong)
    final double distanceKm = double.tryParse(cleanString) ?? 5.0;

    // 3. Calculate: Base + (Distance * Rate)
    final amb = ambulanceTypes[index];
    final double total = amb['basePrice'] + (distanceKm * amb['perKmRate']);

    return total.round();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    final bookingId = 'PULSE-${Random().nextInt(900000) + 100000}';
    const driverPhone = '+91 98765 43210';
    final ambType = ambulanceTypes[selectedAmbulanceIndex];
    final finalPrice = _calculatePrice(selectedAmbulanceIndex);

    AuthService.saveBooking(
      bookingId:     bookingId,
      serviceType:   'Ambulance',
      serviceName:   ambType['type'],
      serviceDetail: 'To: ${widget.hospitalName} | Severity: $problemType',
      amountPaid:    finalPrice,
      paymentId:     response.paymentId ?? 'Unknown',
      patientName:   name,
      patientPhone:  phone,
      earnedPoints:  50,
    );

    globalPulseRewards.value += 50;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BookingSuccessScreen(
          bookingId: bookingId,
          driverPhone: driverPhone,
          paymentId: response.paymentId ?? 'Unknown',
        ),
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Payment Failed: ${response.message}'),
      backgroundColor: AppColors.emergencyRed,
    ));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('External Wallet: ${response.walletName}'),
    ));
  }

  void openCheckout() {
    if (!_formKey.currentState!.validate()) return;
    if (selectedAmbulanceIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an ambulance type')),
      );
      return;
    }
    _formKey.currentState!.save();

    // Convert to paise for Razorpay
    final amountInPaise = _calculatePrice(selectedAmbulanceIndex) * 100;

    final options = {
      'key': 'rzp_test_SPedNnmK5tdvab',
      'amount': amountInPaise,
      'name': 'PulseOne Emergency',
      'description': 'Ambulance to ${widget.hospitalName}',
      'prefill': {'contact': phone, 'name': name},
      'theme': {'color': '#FF3B3B'},
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Book Ambulance', style: TextStyle(color: txtPri)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Destination banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.emergencyRed.withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.location_on, color: AppColors.emergencyRed, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${widget.hospitalName}  •  ${widget.distance}',
                    style: TextStyle(color: txtPri, fontWeight: FontWeight.w700),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 24),
            _sectionLabel('Patient Details', txtSec),
            const SizedBox(height: 12),

            _field('Patient Name', Icons.person_outline_rounded, surface, txtPri,
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => name = v!),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                flex: 2,
                child: _field(
                  'Phone Number', Icons.phone_outlined, surface, txtPri,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v!.length < 10 ? 'Invalid' : null,
                  onSaved: (v) => phone = v!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  'Age', Icons.cake_outlined, surface, txtPri,
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  onSaved: (v) => age = v!,
                ),
              ),
            ]),
            const SizedBox(height: 12),

            // Severity dropdown
            DropdownButtonFormField<String>(
              value: problemType,
              dropdownColor: context.bgElevated,
              style: TextStyle(color: txtPri),
              decoration: InputDecoration(
                labelText: 'Severity Level',
                prefixIcon: const Icon(Icons.warning_amber_rounded),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: context.cardBorder)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: context.cardBorder)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.medicalBlue, width: 1.5)),
              ),
              items: ['Normal', 'Intermediate', 'Critical']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v, style: TextStyle(color: txtPri))))
                  .toList(),
              onChanged: (v) => setState(() => problemType = v!),
            ),
            const SizedBox(height: 12),

            // Pregnancy toggle
            Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: isPregnancyRelated
                        ? const Color(0xFFEC407A).withOpacity(0.4)
                        : context.cardBorder),
              ),
              child: SwitchListTile(
                title: Text('Pregnancy Related?',
                    style: TextStyle(color: txtPri, fontWeight: FontWeight.w600)),
                subtitle: Text('Dispatches specialized maternity vehicle',
                    style: TextStyle(color: txtSec, fontSize: 12)),
                value: isPregnancyRelated,
                activeColor: const Color(0xFFEC407A),
                onChanged: (v) {
                  setState(() {
                    isPregnancyRelated = v;
                    if (v) selectedAmbulanceIndex = 2;
                  });
                },
              ),
            ),

            const SizedBox(height: 24),
            _sectionLabel('Select Ambulance Type', txtSec),
            const SizedBox(height: 12),

            ...List.generate(ambulanceTypes.length, (i) {
              final amb = ambulanceTypes[i];
              final isSelected = selectedAmbulanceIndex == i;
              final Color accent = amb['accent'] as Color;
              final Color bg = amb['bg'] as Color;

              // Call the dynamic price calculator
              final int dynamicPrice = _calculatePrice(i);

              return GestureDetector(
                onTap: () => setState(() => selectedAmbulanceIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? bg : card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? accent : context.cardBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [BoxShadow(color: accent.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 4))]
                        : [],
                  ),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.emergency_rounded, color: accent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(amb['type'],
                              style: TextStyle(color: txtPri, fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(amb['facilities'],
                              style: TextStyle(color: txtSec, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('Base: ₹${amb['basePrice']} + ₹${amb['perKmRate']}/km',
                              style: TextStyle(color: accent.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Text('₹$dynamicPrice',
                        style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.w900)),
                  ]),
                ),
              );
            }),

            const SizedBox(height: 24),

            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(colors: AppColors.emergencyGradient),
                boxShadow: [
                  BoxShadow(color: AppColors.emergencyRed.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: ElevatedButton(
                onPressed: openCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  selectedAmbulanceIndex == -1
                      ? 'Select an Ambulance'
                      : 'Pay ₹${_calculatePrice(selectedAmbulanceIndex)} & Book',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, Color color) =>
      Text(text,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8));

  Widget _field(
      String label, IconData icon, Color fillColor, Color textColor, {
        TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
        required void Function(String?) onSaved,
      }) {
    return TextFormField(
      keyboardType: keyboardType,
      style: TextStyle(color: textColor, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: context.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: context.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.medicalBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emergencyRed),
        ),
      ),
      validator: validator ?? (v) => v!.isEmpty ? 'Required' : null,
      onSaved: onSaved,
    );
  }
}