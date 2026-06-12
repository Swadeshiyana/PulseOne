import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'dart:math';
import 'booking_success_screen.dart';
import 'patient_global_state.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../features/auth/services/auth_service.dart';

class CabBookingScreen extends StatefulWidget {
  final String hospitalName;
  final String distance;
  const CabBookingScreen({
    super.key,
    required this.hospitalName,
    required this.distance,
  });
  @override
  State<CabBookingScreen> createState() =>
      _CabBookingScreenState();
}

class _CabBookingScreenState
    extends State<CabBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late Razorpay _razorpay;

  String name       = '';
  String phone      = '';
  int    passengers = 1;
  int    selectedCabIndex = -1;

  // ── Dynamic Pricing Data ──
  final List<Map<String, dynamic>> cabTypes = [
    {
      'type': 'Pulse Mini',
      'desc': 'Compact & affordable. Seats 3.',
      'basePrice': 50,  // Base pickup fee
      'perKmRate': 15,  // ₹15 per km
      'accent': AppColors.accentAmber,
      'bg': const Color(0xFF1F1800),
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'type': 'Pulse Sedan',
      'desc': 'Comfortable rides. Seats 4.',
      'basePrice': 80,
      'perKmRate': 20,
      'accent': AppColors.medicalBlue,
      'bg': const Color(0xFF0D1B2A),
      'icon': Icons.local_taxi_rounded,
    },
    {
      'type': 'Pulse SUV',
      'desc': 'Extra space for family. Seats 6.',
      'basePrice': 120,
      'perKmRate': 30,
      'accent': AppColors.accentGreen,
      'bg': const Color(0xFF091A0F),
      'icon': Icons.airport_shuttle_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  // ── Calculate dynamic price based on distance ──
  int _calculatePrice(int index) {
    if (index == -1) return 0;

    // Clean the distance string
    final cleanString = widget.distance.replaceAll(RegExp(r'[^\d.]'), '');

    // Parse to double
    final double distanceKm = double.tryParse(cleanString) ?? 5.0;

    // Calculate: Base + (Distance * Rate)
    final cab = cabTypes[index];
    final double total = cab['basePrice'] + (distanceKm * cab['perKmRate']);

    return total.round();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    final bookingId = 'CAB-${Random().nextInt(90000) + 10000}';
    const driverPhone = '+91 98765 00000';
    final cabType = cabTypes[selectedCabIndex];
    final finalPrice = _calculatePrice(selectedCabIndex);

    AuthService.saveBooking(
      bookingId:     bookingId,
      serviceType:   'Cab',
      serviceName:   cabType['type'],
      serviceDetail: 'To: ${widget.hospitalName} | Passengers: $passengers',
      amountPaid:    finalPrice,
      paymentId:     response.paymentId ?? 'Unknown',
      patientName:   name,
      patientPhone:  phone,
      earnedPoints:  20,
    );

    globalPulseRewards.value += 20;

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

  void openCheckout() {
    if (!_formKey.currentState!.validate()) return;
    if (selectedCabIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a cab type')),
      );
      return;
    }
    _formKey.currentState!.save();

    // Convert to paise for Razorpay
    final amountInPaise = _calculatePrice(selectedCabIndex) * 100;

    final options = {
      'key': 'rzp_test_SPedNnmK5tdvab',
      'amount': amountInPaise,
      'name': 'PulseOne Cabs',
      'description': 'Ride to ${widget.hospitalName}',
      'prefill': {'contact': phone, 'name': name},
      'theme': {'color': '#FFB300'},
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
    final elevated = context.bgElevated;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final border  = context.cardBorder;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Book a Cab', style: TextStyle(color: txtPri)),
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
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentAmber.withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.location_on, color: AppColors.accentAmber, size: 20),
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
            _sectionLabel('Passenger Details', txtSec),
            const SizedBox(height: 12),

            _field('Rider Name', Icons.person_outline_rounded, surface, border, txtPri,
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => name = v!),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                flex: 2,
                child: _field(
                  'Phone Number', Icons.phone_outlined, surface, border, txtPri,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v!.length < 10 ? 'Invalid' : null,
                  onSaved: (v) => phone = v!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: passengers,
                  dropdownColor: elevated,
                  style: TextStyle(color: txtPri),
                  decoration: InputDecoration(
                    labelText: 'Seats',
                    labelStyle: TextStyle(color: txtSec),
                    filled: true,
                    fillColor: surface,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: border)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: border)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.medicalBlue, width: 1.5)),
                  ),
                  items: [1, 2, 3, 4, 5, 6]
                      .map((v) => DropdownMenuItem(value: v, child: Text('$v', style: TextStyle(color: txtPri))))
                      .toList(),
                  onChanged: (v) => setState(() => passengers = v!),
                ),
              ),
            ]),

            const SizedBox(height: 24),
            _sectionLabel('Select Cab Type', txtSec),
            const SizedBox(height: 12),

            ...List.generate(cabTypes.length, (i) {
              final cab = cabTypes[i];
              final isSelected = selectedCabIndex == i;
              final Color accent = cab['accent'] as Color;
              final Color cabBg = cab['bg'] as Color;

              // Call dynamic price calculator
              final int dynamicPrice = _calculatePrice(i);

              return GestureDetector(
                onTap: () => setState(() => selectedCabIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? cabBg : card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? accent : border,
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
                      child: Icon(cab['icon'] as IconData, color: accent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cab['type'],
                              style: TextStyle(color: txtPri, fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(cab['desc'], style: TextStyle(color: txtSec, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('Base: ₹${cab['basePrice']} + ₹${cab['perKmRate']}/km',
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
                gradient: const LinearGradient(colors: AppColors.amberGradient),
                boxShadow: [
                  BoxShadow(color: AppColors.accentAmber.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 7)),
                ],
              ),
              child: ElevatedButton(
                onPressed: openCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  selectedCabIndex == -1
                      ? 'Select a Cab'
                      : 'Pay ₹${_calculatePrice(selectedCabIndex)} & Book Ride',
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
      String label, IconData icon, Color fillColor, Color borderColor, Color textColor, {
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
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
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