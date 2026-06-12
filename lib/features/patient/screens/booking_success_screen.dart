import 'package:flutter/material.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class BookingSuccessScreen extends StatelessWidget {
  final String bookingId;
  final String driverPhone;
  final String paymentId;

  const BookingSuccessScreen({
    super.key,
    required this.bookingId,
    required this.driverPhone,
    required this.paymentId,
  });

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        automaticallyImplyLeading: false,
        title: Text('Booking Confirmed',
            style: TextStyle(color: txtPri)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen
                      .withOpacity(0.12),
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
              const SizedBox(height: 28),

              Text('Ambulance is on the way!',
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  )),
              const SizedBox(height: 8),
              Text(
                'Please stay calm and keep your '
                    'phone nearby.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: txtSec, fontSize: 14),
              ),
              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius:
                  BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.accentGreen
                          .withOpacity(0.2)),
                ),
                child: Column(children: [
                  _row('Booking ID', bookingId,
                      AppColors.medicalBlue,
                      txtSec, txtPri),
                  Divider(
                      color: context.divider,
                      height: 24),
                  _row('Payment ID', paymentId,
                      AppColors.accentPurple,
                      txtSec, txtPri),
                  Divider(
                      color: context.divider,
                      height: 24),
                  _row('Driver Contact', driverPhone,
                      AppColors.accentGreen,
                      txtSec, txtPri),
                ]),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(14),
                    gradient: const LinearGradient(
                        colors:
                        AppColors.greenGradient),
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
                        Icons.call_rounded),
                    label: const Text(
                        'Call Driver Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              14)),
                      padding:
                      const EdgeInsets.symmetric(
                          vertical: 15),
                    ),
                    onPressed: () =>
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content:
                          Text('Opening dialer…'),
                          backgroundColor:
                          AppColors.accentGreen,
                          behavior:
                          SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.all(
                                  Radius.circular(
                                      12))),
                          margin: EdgeInsets.all(16),
                        )),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              TextButton(
                onPressed: () =>
                    Navigator.popUntil(
                        context,
                        ModalRoute.withName(
                            '/patient_home')),
                child: const Text(
                    'Return to Dashboard',
                    style: TextStyle(
                      color: AppColors.emergencyRed,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value,
      Color color, Color labelColor,
      Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: labelColor, fontSize: 14)),
        Flexible(
          child: Text(value,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.right),
        ),
      ],
    );
  }
}