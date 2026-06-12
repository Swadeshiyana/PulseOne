import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../widgets/pulse_logo.dart';
import '../../../features/patient/screens/patient_landing_page.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otp = TextEditingController();

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  void _verify() {
    final code = _otp.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter any 4-digit OTP (mocked)')),
      );
      return;
    }

    // Mark as logged in in the AppState
    context.read<AppState>().login(name: widget.name, phone: widget.phone);

    // Navigate to the Patient Landing Page and clear the stack
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PatientLandingPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const PulseLogo(size: 38)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Text(
                'Verify OTP',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'We sent a mock OTP to ${widget.phone}.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _otp,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'OTP (mock)',
                  hintText: '1234',
                  prefixIcon: Icon(Icons.sms),
                ),
                onSubmitted: (_) => _verify(),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _verify,
                icon: const Icon(Icons.verified),
                label: const Text('Verify & Continue'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Change number'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
