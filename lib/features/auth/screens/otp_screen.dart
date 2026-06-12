import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../services/otp_service.dart';
import '../../driver/screens/driver_dashboard.dart';
import '../../hospital/screens/hospital_dashboard.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String role;
  final String? driverId;
  final String? hospitalId;
  final Map<String, dynamic>? userData;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.role,
    this.driverId,
    this.hospitalId,
    this.userData,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  bool   _isLoading    = false;
  bool   _isResending  = false;
  int    _secondsLeft  = 60;
  String? _verificationId;

  @override
  void initState() {
    super.initState();
    _sendOtp();
    _startTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
        _startTimer();
      }
    });
  }

  Future<void> _sendOtp() async {
    await OtpService.sendOtp(
      phoneNumber: widget.phoneNumber,
      onCodeSent: (verificationId) {
        if (mounted) {
          setState(() => _verificationId = verificationId);
        }
      },
      onError: (error) {
        if (mounted) {
          _showError(error);
        }
      },
      onAutoVerified: (credential) async {
        // Auto-verified — sign in directly AND create account if needed
        final result = await OtpService.signInWithCredential(
          credential,
          userData: widget.userData,
        );
        if (mounted && result['error'] == null) {
          _navigateAfterVerification();
        } else if (mounted && result['error'] != null) {
          _showError(result['error']);
        }
      },
    );
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length < 6) {
      _showError('Please enter the complete 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    final result = await OtpService.verifyOtp(
      otp: _otpController.text,
      verificationId: _verificationId,
      userData: widget.userData,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['error'] != null) {
      _showError(result['error']);
      return;
    }

    _navigateAfterVerification();
  }

  void _navigateAfterVerification() {
    if (widget.role == 'Patient') {
      // 1. Show the success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Account created successfully! Please login.', style: TextStyle(fontSize: 14)),
          ]),
          backgroundColor: AppColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );

      // 2. Redirect back to the Login Screen (the '/' route)
      Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);

    } else if (widget.role == 'Driver/Cab') {
      final data = widget.userData ?? {};
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => DriverDashboard(
            isAmbulance: data['isAmbulance'] ?? false,
            driverId:    data['driverId'] ?? widget.driverId ?? '',
          ),
        ),
            (_) => false,
      );

    } else if (widget.role == 'Hospital') {
      final data = widget.userData ?? {};
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => HospitalDashboard(
            hospitalId: data['hospitalId'] ??
                widget.hospitalId ?? '',
          ),
        ),
            (_) => false,
      );
    }
  }

  Future<void> _resendOtp() async {
    if (_secondsLeft > 0) return;
    setState(() {
      _isResending  = true;
      _secondsLeft  = 60;
    });
    await _sendOtp();
    if (mounted) {
      setState(() => _isResending = false);
      _startTimer();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline_rounded,
              color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message,
              style: const TextStyle(fontSize: 13))),
        ]),
        backgroundColor: AppColors.emergencyRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;
    final surface = context.bgSurface;
    final border  = context.cardBorder;

    // OTP box style
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 56,
      textStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: txtPri,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: const Border.fromBorderSide(
          BorderSide(
              color: AppColors.emergencyRed, width: 2),
        ),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: AppColors.emergencyRed.withOpacity(0.1),
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.emergencyRed),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Verify Phone',
            style: TextStyle(color: txtPri)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // ── Icon ──────────────────────────────
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.emergencyRed
                        .withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.phone_android_rounded,
                    color: AppColors.emergencyRed,
                    size: 48,
                  ),
                ),

                const SizedBox(height: 28),

                // ── Title ─────────────────────────────
                Text('OTP Sent!',
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    )),
                const SizedBox(height: 8),
                Text(
                  'We sent a 6-digit OTP to',
                  style: TextStyle(
                      color: txtSec, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.phoneNumber,
                  style: const TextStyle(
                    color: AppColors.emergencyRed,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 36),

                // ── OTP Input ─────────────────────────
                Pinput(
                  controller: _otpController,
                  length: 6,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  submittedPinTheme: submittedPinTheme,
                  keyboardType: TextInputType.number,
                  onCompleted: (_) => _verifyOtp(),
                  cursor: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.end,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(
                            bottom: 9),
                        width: 22,
                        height: 2,
                        color: AppColors.emergencyRed,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // ── Verify Button ─────────────────────
                _isLoading
                    ? const CircularProgressIndicator(
                    color: AppColors.emergencyRed)
                    : Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(14),
                    gradient: const LinearGradient(
                        colors: AppColors
                            .emergencyGradient),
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
                    onPressed: _verifyOtp,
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
                    child: const Text('VERIFY OTP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        )),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Resend OTP ────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius:
                    BorderRadius.circular(14),
                    border: Border.all(
                        color: border),
                  ),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text('Didn\'t receive OTP?',
                              style: TextStyle(
                                color: txtSec,
                                fontSize: 13,
                              )),
                          if (_secondsLeft > 0)
                            Text(
                              'Resend in ${_secondsLeft}s',
                              style: TextStyle(
                                color: txtMut,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      GestureDetector(
                        onTap: _secondsLeft == 0
                            ? _resendOtp
                            : null,
                        child: Container(
                          padding:
                          const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8),
                          decoration: BoxDecoration(
                            color: _secondsLeft == 0
                                ? AppColors.emergencyRed
                                .withOpacity(0.12)
                                : surface,
                            borderRadius:
                            BorderRadius.circular(10),
                            border: Border.all(
                              color: _secondsLeft == 0
                                  ? AppColors.emergencyRed
                                  .withOpacity(0.4)
                                  : border,
                            ),
                          ),
                          child: _isResending
                              ? const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors
                                  .emergencyRed,
                            ),
                          )
                              : Text(
                            'Resend OTP',
                            style: TextStyle(
                              color: _secondsLeft == 0
                                  ? AppColors
                                  .emergencyRed
                                  : txtMut,
                              fontSize: 13,
                              fontWeight:
                              FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Wrong number ──────────────────────
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context),
                  child: Text(
                    'Wrong number? Go back',
                    style: TextStyle(
                      color: txtSec,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}