import 'package:flutter/material.dart';
import '../../../ui/widgets/live_pulse_icon.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../services/auth_service.dart';
import '../../driver/screens/driver_dashboard.dart';
import '../../hospital/screens/hospital_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  final _formKey            = GlobalKey<FormState>();
  String  selectedRole      = 'Patient';
  bool    _obscurePass      = true;
  bool    _isLoading        = false;

  final _emailController    = TextEditingController();
  final _idController       = TextEditingController();
  final _passwordController = TextEditingController();

  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(
        parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _emailController.dispose();
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Email validator ────────────────────────────────
  // Proper RFC-style regex — rejects bare "@" or missing TLD
  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Email address is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(v.trim())) {
      return 'Enter a valid email (e.g. user@domain.com)';
    }
    return null;
  }

  // ── Password validator ─────────────────────────────
  // Alphanumeric + case-sensitive:
  //   • Min 8 characters
  //   • At least 1 uppercase letter (A–Z)
  //   • At least 1 lowercase letter (a–z)
  //   • At least 1 digit (0–9)
  //   • At least 1 special character
  String? _passwordValidator(String? v) {
    if (v == null || v.isEmpty) {
      return 'Password is required';
    }
    if (v.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!v.contains(RegExp(r'[A-Z]'))) {
      return 'Must contain at least one uppercase letter (A–Z)';
    }
    if (!v.contains(RegExp(r'[a-z]'))) {
      return 'Must contain at least one lowercase letter (a–z)';
    }
    if (!v.contains(RegExp(r'[0-9]'))) {
      return 'Must contain at least one digit (0–9)';
    }
    if (!v.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]'))) {
      return 'Must contain at least one special character (!@#\$…)';
    }
    return null;
  }

  Future<void> handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    if (selectedRole == 'Patient') {
      final result = await AuthService.loginPatient(
        email:    _emailController.text.trim(),
        password: _passwordController.text, // preserve exact case
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (result['error'] != null) {
        _showError(result['error']);
        return;
      }
      Navigator.pushReplacementNamed(context, '/patient_home');

    } else if (selectedRole == 'Driver/Cab') {
      final result = await AuthService.loginDriver(
        driverId: _idController.text.trim().toUpperCase(),
        password: _passwordController.text, // preserve exact case
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (result['error'] != null) {
        _showError(result['error']);
        return;
      }
      final data = result['data'] as Map<String, dynamic>;
      Navigator.pushReplacement(context,
          MaterialPageRoute(
            builder: (_) => DriverDashboard(
              isAmbulance: data['isAmbulance'] ?? false,
              driverId:    data['driverId'] ?? '',
            ),
          ));

    } else if (selectedRole == 'Hospital') {
      final result = await AuthService.loginHospital(
        hospitalId: _idController.text.trim().toUpperCase(),
        password:   _passwordController.text, // preserve exact case
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (result['error'] != null) {
        _showError(result['error']);
        return;
      }
      final data = result['data'] as Map<String, dynamic>;
      Navigator.pushReplacement(context,
          MaterialPageRoute(
            builder: (_) => HospitalDashboard(
              hospitalId: data['hospitalId'] ?? '',
            ),
          ));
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
    final bg     = context.bgDark;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 44),

                  const Center(child: LivePulseIcon(size: 120)),
                  const SizedBox(height: 18),

                  Text('PulseOne',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: txtPri,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'We care for each PULSE...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: txtSec),
                  ),
                  const SizedBox(height: 44),

                  _Label(text: 'Login as', color: txtSec),
                  const SizedBox(height: 10),
                  _RoleSelector(
                    selected: selectedRole,
                    onChanged: (r) => setState(() {
                      selectedRole = r;
                      _emailController.clear();
                      _idController.clear();
                      _passwordController.clear();
                    }),
                  ),
                  const SizedBox(height: 24),

                  // ── Identifier field (email or ID) ──
                  if (selectedRole == 'Patient') ...[
                    _Label(text: 'Email Address', color: txtSec),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      style: TextStyle(color: txtPri, fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _emailValidator,
                    ),
                  ] else if (selectedRole == 'Driver/Cab') ...[
                    _Label(text: 'Driver ID', color: txtSec),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _idController,
                      textCapitalization:
                      TextCapitalization.characters,
                      style: const TextStyle(
                        color: AppColors.accentAmber,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        fontSize: 15,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'AMB-XXXXXXX or CAB-XXXXXXX',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (v) => v!.isEmpty
                          ? 'Enter your Driver ID'
                          : null,
                    ),
                  ] else ...[
                    _Label(text: 'Hospital ID', color: txtSec),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _idController,
                      textCapitalization:
                      TextCapitalization.characters,
                      style: const TextStyle(
                        color: AppColors.medicalBlue,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        fontSize: 15,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'HOSP-XXXXXXX',
                        prefixIcon:
                        Icon(Icons.local_hospital_outlined),
                      ),
                      validator: (v) => v!.isEmpty
                          ? 'Enter your Hospital ID'
                          : null,
                    ),
                  ],

                  const SizedBox(height: 20),

                  // ── Password field ──────────────────
                  _Label(text: 'Password', color: txtSec),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePass,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: TextStyle(color: txtPri, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'e.g. Pulse@123',
                      prefixIcon:
                      const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () => setState(
                                () => _obscurePass = !_obscurePass),
                      ),
                    ),
                    validator: _passwordValidator,
                  ),

                  // ── Password requirements hint ──────
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.medicalBlue.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.medicalBlue
                              .withOpacity(0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.info_outline_rounded,
                              color: AppColors.medicalBlue, size: 14),
                          const SizedBox(width: 6),
                          Text('Password must contain:',
                              style: TextStyle(
                                color: txtSec,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              )),
                        ]),
                        const SizedBox(height: 6),
                        _passwordRule(
                            'At least 8 characters', txtSec),
                        _passwordRule(
                            'One uppercase letter (A–Z)', txtSec),
                        _passwordRule(
                            'One lowercase letter (a–z)', txtSec),
                        _passwordRule('One number (0–9)', txtSec),
                        _passwordRule(
                            'One special character (!@#\$…)', txtSec),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Login button ────────────────────
                  _isLoading
                      ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.emergencyRed))
                      : Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                          colors: AppColors.emergencyGradient),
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
                      onPressed: handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16),
                      ),
                      child: const Text('LOGIN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?  ",
                          style: TextStyle(
                              color: txtSec, fontSize: 14)),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/signup'),
                        child: const Text('Sign Up',
                          style: TextStyle(
                            color: AppColors.medicalBlue,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordRule(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(children: [
        const SizedBox(width: 20),
        const Icon(Icons.circle,
            size: 4, color: AppColors.medicalBlue),
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(color: color, fontSize: 11)),
      ]),
    );
  }
}

// ── Label widget ───────────────────────────────────────
class _Label extends StatelessWidget {
  final String text;
  final Color  color;
  const _Label({required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Text(text,
    style: TextStyle(
      color: color,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
    ),
  );
}

// ── Role selector ──────────────────────────────────────
class _RoleSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _RoleSelector(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final surface = context.bgSurface;
    final txtMut  = context.textMuted;

    final roles = [
      ('Patient', Icons.personal_injury_outlined,
      AppColors.emergencyRed),
      ('Driver/Cab', Icons.local_taxi_outlined,
      AppColors.accentAmber),
      ('Hospital', Icons.local_hospital_outlined,
      AppColors.medicalBlue),
    ];

    return Row(
      children: roles.map((r) {
        final bool active = selected == r.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(r.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(right: 8),
              padding:
              const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: active
                    ? r.$3.withOpacity(0.12)
                    : surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active
                      ? r.$3
                      : txtMut.withOpacity(0.2),
                  width: active ? 1.5 : 1,
                ),
              ),
              child: Column(children: [
                Icon(r.$2,
                    color: active ? r.$3 : txtMut, size: 22),
                const SizedBox(height: 5),
                Text(r.$1.split('/').first,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active ? r.$3 : txtMut,
                    letterSpacing: 0.3,
                  ),
                ),
              ]),
            ),
          ),
        );
      }).toList(),
    );
  }
}