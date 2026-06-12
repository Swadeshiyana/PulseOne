import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../theme/pulse_theme.dart';
import '../widgets/pulse_logo.dart';
import 'auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    context.read<AppState>().completeOnboarding();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      _OnboardPage(
        icon: Icons.local_hospital,
        title: 'Emergency SOS',
        subtitle: 'Instant access to help with a single tap.',
        color: AppColors.emergencyRed,
      ),
      _OnboardPage(
        icon: Icons.emergency,
        title: 'Ambulance Booking',
        subtitle: 'Choose the right ambulance type for your needs.',
        color: AppColors.ambulanceBlue,
      ),
      _OnboardPage(
        icon: Icons.directions_car,
        title: 'Cab Fallback',
        subtitle: 'Non-critical transport when ambulances are busy.',
        color: AppColors.healthGreen,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const PulseLogo(size: 38),
        actions: [
          TextButton(
            onPressed: _finish,
            child: const Text('Skip'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _index = i),
              children: pages,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Row(
              children: [
                _Dots(count: pages.length, index: _index),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    if (_index == pages.length - 1) {
                      _finish();
                      return;
                    }
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOut,
                    );
                  },
                  child: Text(_index == pages.length - 1 ? 'Get Started' : 'Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(icon, color: color, size: 46),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        count,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.only(right: 8),
          width: i == index ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == index ? AppColors.emergencyRed : AppColors.cardBorder,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

