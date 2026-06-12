import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../services/auth_service.dart';
import 'otp_screen.dart'; // ← ADDED THIS IMPORT

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  String  selectedRole      = 'Patient';
  String? bloodGroup;
  String  driverVehicleType = 'Cab';
  bool    _isLoading        = false;
  bool    _obscurePass      = true;   // ← toggle added

  String _savedName          = '';
  String _savedEmail         = '';
  String _savedPassword      = '';
  String _savedPhone         = '';
  String _savedAddress       = '';
  String _savedVehicleNumber = '';

  String? driverIdProofName;
  String? driverRcDocsName;
  String? hospitalRegDocsName;
  String? hospitalLicenseDocsName;

  Future<void> _pickDocument(String docType) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null) {
      setState(() {
        final name = result.files.single.name;
        if (docType == 'driverId')        { driverIdProofName       = name; }
        if (docType == 'driverRc')        { driverRcDocsName        = name; }
        if (docType == 'hospitalReg')     { hospitalRegDocsName     = name; }
        if (docType == 'hospitalLicense') { hospitalLicenseDocsName = name; }
      });
    }
  }

  // ── Email validator ────────────────────────────────
  // Proper RFC-compliant regex (rejects "abc@" or "@.com")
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

  // ── Phone validator ────────────────────────────────
  // Indian mobile: 10 digits, starts with 6–9
  String? _phoneValidator(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Phone number is required';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      return 'Enter a valid 10-digit mobile number';
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return 'Number must start with 6, 7, 8, or 9';
    }
    return null;
  }

  // ── Password validator ─────────────────────────────
  // Alphanumeric + case-sensitive:
  //   • Min 8 characters
  //   • At least 1 uppercase letter
  //   • At least 1 lowercase letter
  //   • At least 1 digit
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

  Future<void> handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    // ==========================================
    // NEW OTP LOGIC FOR PATIENTS ONLY
    // ==========================================
    if (selectedRole == 'Patient') {
      // 1. Bundle up all the user data
      final patientData = {
        'name': _savedName,
        'email': _savedEmail,
        'password': _savedPassword,
        'phone': _savedPhone,
        'bloodGroup': bloodGroup ?? 'O+',
        'role': 'Patient',
      };

      // 2. Navigate straight to OtpScreen, passing the data and formatted phone
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            phoneNumber: '+91$_savedPhone', // Assuming India formatting
            role: 'Patient',
            userData: patientData,
          ),
        ),
      );
      return; // Stop here, do not run the rest of the function!
    }

    // ==========================================
    // EXISTING LOGIC FOR DRIVERS/HOSPITALS
    // ==========================================
    setState(() => _isLoading = true);

    if (selectedRole == 'Driver/Cab') {
      final result = await AuthService.signUpDriver(
        password:      _savedPassword,
        name:          _savedName,
        phone:         _savedPhone,
        email:         _savedEmail,
        address:       _savedAddress,
        vehicleType:   driverVehicleType,
        vehicleNumber: _savedVehicleNumber,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (result['error'] != null) {
        _showError(result['error']);
        return;
      }
      _showIdDialog(result['driverId']);

    } else if (selectedRole == 'Hospital') {
      final result = await AuthService.signUpHospital(
        password:     _savedPassword,
        hospitalName: _savedName,
        phone:        _savedPhone,
        email:        _savedEmail,
        address:      _savedAddress,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (result['error'] != null) {
        _showError(result['error']);
        return;
      }
      _showIdDialog(result['hospitalId']);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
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
      duration: const Duration(seconds: 4),
    ));
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle_outline_rounded,
            color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Text(message, style: const TextStyle(fontSize: 14)),
      ]),
      backgroundColor: AppColors.accentGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  void _showIdDialog(String id) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.accentGreen, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Registration Successful!',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Save your unique login ID carefully.\n'
                    'You will need it every time you log in.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    vertical: 18, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.accentAmber.withOpacity(0.4)),
                ),
                child: SelectableText(
                  id,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: AppColors.accentAmber,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Hold to copy',
                style: TextStyle(
                    color: AppColors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                        colors: AppColors.emergencyGradient),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text("I've saved it — Continue",
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final txtPri = context.textPrimary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: txtPri, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Create Account',
          style: TextStyle(
            color: txtPri,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionHeader('Registering as'),
              const SizedBox(height: 10),
              _RoleChooser(
                selected: selectedRole,
                onChanged: (v) => setState(() => selectedRole = v),
              ),
              const SizedBox(height: 24),

              if (selectedRole == 'Patient')    _buildPatientForm(),
              if (selectedRole == 'Driver/Cab') _buildDriverForm(),
              if (selectedRole == 'Hospital')   _buildHospitalForm(),

              const SizedBox(height: 28),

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
                      color: AppColors.emergencyRed.withOpacity(0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('REGISTER',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Patient form ───────────────────────────────────
  Widget _buildPatientForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Personal Details'),
        const SizedBox(height: 12),
        _field('Full Name', Icons.person_outline_rounded,
            onSaved: (v) => _savedName = v!.trim()),
        _field('Email Address', Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: _emailValidator,
            onSaved: (v) => _savedEmail = v!.trim()),
        _field('Phone Number', Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: _phoneValidator,
            onSaved: (v) => _savedPhone = v!.trim()),
        const SizedBox(height: 4),
        _sectionHeader('Health Info'),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<String>(
            value: bloodGroup,
            dropdownColor: AppColors.bgElevated,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Blood Group',
              prefixIcon: const Icon(Icons.bloodtype_outlined,
                  color: AppColors.emergencyRed),
              filled: true,
              fillColor: AppColors.bgSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                    color: AppColors.textMuted.withOpacity(0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                    color: AppColors.textMuted.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                    color: AppColors.medicalBlue, width: 1.5),
              ),
            ),
            items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                .map((bg) => DropdownMenuItem(
                value: bg,
                child: Text(bg,
                    style: const TextStyle(
                        color: AppColors.textPrimary))))
                .toList(),
            onChanged: (v) => setState(() => bloodGroup = v),
            validator: (v) => v == null ? 'Select blood group' : null,
          ),
        ),
        _sectionHeader('Security'),
        const SizedBox(height: 12),
        _passwordHintBox(),
        const SizedBox(height: 12),
        _field('Password', Icons.lock_outline_rounded,
            isPassword: true,
            validator: _passwordValidator,
            onSaved: (v) => _savedPassword = v!),
      ],
    );
  }

  // ── Driver form ────────────────────────────────────
  Widget _buildDriverForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Vehicle Type'),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          child: DropdownButtonFormField<String>(
            value: driverVehicleType,
            dropdownColor: AppColors.bgElevated,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'I drive a',
              prefixIcon:
              const Icon(Icons.directions_car_outlined),
              filled: true,
              fillColor: AppColors.bgSurface,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: AppColors.textMuted.withOpacity(0.2))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: AppColors.textMuted.withOpacity(0.2))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.medicalBlue, width: 1.5)),
            ),
            items: ['Cab', 'Ambulance']
                .map((t) => DropdownMenuItem(
                value: t,
                child: Text(t,
                    style: const TextStyle(
                        color: AppColors.textPrimary))))
                .toList(),
            onChanged: (v) => setState(() => driverVehicleType = v!),
          ),
        ),
        _sectionHeader('Personal Details'),
        const SizedBox(height: 12),
        _field('Driver Full Name', Icons.person_outline_rounded,
            onSaved: (v) => _savedName = v!.trim()),
        _field('Email Address', Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: _emailValidator,
            onSaved: (v) => _savedEmail = v!.trim()),
        _field('Phone Number', Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: _phoneValidator,
            onSaved: (v) => _savedPhone = v!.trim()),
        _field('Residential Address', Icons.home_outlined,
            onSaved: (v) => _savedAddress = v!.trim()),
        const SizedBox(height: 8),
        _uploadBtn('Upload ID Proof (Aadhaar/License)',
            'driverId', driverIdProofName),
        const SizedBox(height: 16),
        _sectionHeader('Vehicle Details'),
        const SizedBox(height: 12),
        _field('Vehicle Owner Name', Icons.person_outline_rounded,
            onSaved: (v) {}),
        _field('Registration Number', Icons.directions_car_outlined,
            onSaved: (v) => _savedVehicleNumber = v!.trim()),
        _field('Vehicle Model / Details', Icons.description_outlined,
            onSaved: (v) {}),
        _uploadBtn('Upload Vehicle RC & Documents',
            'driverRc', driverRcDocsName),
        const SizedBox(height: 16),
        _sectionHeader('Security'),
        const SizedBox(height: 12),
        _passwordHintBox(),
        const SizedBox(height: 12),
        _field('Password', Icons.lock_outline_rounded,
            isPassword: true,
            validator: _passwordValidator,
            onSaved: (v) => _savedPassword = v!),
      ],
    );
  }

  // ── Hospital form ──────────────────────────────────
  Widget _buildHospitalForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Hospital Details'),
        const SizedBox(height: 12),
        _field('Hospital Name', Icons.local_hospital_outlined,
            onSaved: (v) => _savedName = v!.trim()),
        _field('Official Email', Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: _emailValidator,
            onSaved: (v) => _savedEmail = v!.trim()),
        _field('Emergency Contact', Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: _phoneValidator,
            onSaved: (v) => _savedPhone = v!.trim()),
        _field('Hospital Address', Icons.location_on_outlined,
            onSaved: (v) => _savedAddress = v!.trim()),
        const SizedBox(height: 8),
        _uploadBtn('Upload Hospital Registration Docs',
            'hospitalReg', hospitalRegDocsName),
        _uploadBtn('Upload Medical License',
            'hospitalLicense', hospitalLicenseDocsName),
        const SizedBox(height: 16),
        _sectionHeader('Security'),
        const SizedBox(height: 12),
        _passwordHintBox(),
        const SizedBox(height: 12),
        _field('Password', Icons.lock_outline_rounded,
            isPassword: true,
            validator: _passwordValidator,
            onSaved: (v) => _savedPassword = v!),
      ],
    );
  }

  // ── Password hint box ──────────────────────────────
  Widget _passwordHintBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.medicalBlue.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppColors.medicalBlue.withOpacity(0.15)),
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
                  color: context.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                )),
          ]),
          const SizedBox(height: 6),
          _passwordRule('At least 8 characters'),
          _passwordRule('One uppercase letter (A–Z)'),
          _passwordRule('One lowercase letter (a–z)'),
          _passwordRule('One number (0–9)'),
          _passwordRule('One special character (!@#\$…)'),
        ],
      ),
    );
  }

  Widget _passwordRule(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(children: [
        const SizedBox(width: 20),
        const Icon(Icons.circle,
            size: 4, color: AppColors.medicalBlue),
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(
                color: context.textSecondary, fontSize: 11)),
      ]),
    );
  }

  // ── Reusable field ─────────────────────────────────
  Widget _field(
      String label,
      IconData icon, {
        bool isPassword = false,
        TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
        required void Function(String?) onSaved,
      }) {
    // Password fields get a show/hide toggle
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        obscureText: isPassword ? _obscurePass : false,
        keyboardType: keyboardType,
        autocorrect: false,
        enableSuggestions: !isPassword,
        style: const TextStyle(
            color: AppColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(
              _obscurePass
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.textSecondary,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePass = !_obscurePass),
          )
              : null,
          filled: true,
          fillColor: AppColors.bgSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: AppColors.textMuted.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: AppColors.textMuted.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.medicalBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            const BorderSide(color: AppColors.emergencyRed),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.emergencyRed, width: 1.5),
          ),
        ),
        validator: validator ??
                (v) => v!.isEmpty ? 'This field is required' : null,
        onSaved: onSaved,
      ),
    );
  }

  // ── Upload button ──────────────────────────────────
  Widget _uploadBtn(String label, String docType, String? fileName) {
    final bool hasFile = fileName != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => _pickDocument(docType),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: hasFile
                ? AppColors.accentGreen.withOpacity(0.08)
                : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasFile
                  ? AppColors.accentGreen.withOpacity(0.5)
                  : AppColors.textMuted.withOpacity(0.2),
              width: hasFile ? 1.5 : 1,
            ),
          ),
          child: Row(children: [
            Icon(
              hasFile
                  ? Icons.check_circle_rounded
                  : Icons.upload_file_rounded,
              color: hasFile
                  ? AppColors.accentGreen
                  : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasFile ? fileName : label,
                style: TextStyle(
                  color: hasFile
                      ? AppColors.accentGreen
                      : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight:
                  hasFile ? FontWeight.w600 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: AppColors.textMuted, size: 14),
          ]),
        ),
      ),
    );
  }

  // ── Section header ─────────────────────────────────
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(title,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Role chooser ───────────────────────────────────────
class _RoleChooser extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _RoleChooser(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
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
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding:
              const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: active
                    ? r.$3.withOpacity(0.12)
                    : AppColors.bgSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active
                      ? r.$3
                      : AppColors.textMuted.withOpacity(0.2),
                  width: active ? 1.5 : 1,
                ),
              ),
              child: Column(children: [
                Icon(r.$2,
                    color: active ? r.$3 : AppColors.textMuted,
                    size: 22),
                const SizedBox(height: 5),
                Text(r.$1.split('/').first,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active ? r.$3 : AppColors.textMuted,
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