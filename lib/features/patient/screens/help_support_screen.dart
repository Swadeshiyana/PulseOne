import 'package:flutter/material.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});
  @override
  State<HelpSupportScreen> createState() =>
      _HelpSupportScreenState();
}

class _HelpSupportScreenState
    extends State<HelpSupportScreen> {
  int? _openFaq;

  final List<Map<String, String>> _faqs = [
    {
      'q': 'How do I book an ambulance?',
      'a': 'Tap "INSTANT EMERGENCY" on the dashboard. '
          'Your GPS location is used to find the nearest '
          'available ambulance. Select the type and '
          'confirm your booking with Razorpay payment.',
    },
    {
      'q': 'How are Pulse Rewards earned?',
      'a': 'You earn 50 points per ambulance booking and '
          '20 points per cab ride. Points are visible '
          'in your profile and can be redeemed for '
          'discounts on future bookings.',
    },
    {
      'q': 'Can I track my ambulance in real-time?',
      'a': 'Yes. After booking you are taken to a '
          'tracking screen showing the driver\'s live '
          'location, estimated arrival time, and the '
          'driver\'s phone number.',
    },
    {
      'q': 'How do I cancel a booking?',
      'a': 'Go to My History, find the booking and tap '
          'Cancel. Cancellations before dispatch are '
          'fully refunded. Post-dispatch cancellations '
          'may incur a small cancellation fee.',
    },
    {
      'q': 'Is the video consultation secure?',
      'a': 'All video consultations are end-to-end '
          'encrypted. Every doctor on the platform is '
          'verified by our medical board before listing.',
    },
    {
      'q': 'How does home sample pickup work?',
      'a': 'After booking a lab test with home pickup, '
          'a certified phlebotomist visits your address '
          'at the scheduled time. Reports are delivered '
          'digitally within the time shown on the test.',
    },
    {
      'q': 'What if GPS is turned off?',
      'a': 'A prompt will appear asking you to enable '
          'GPS or search manually. You can type any '
          'address and PulseOne will use that location '
          'to find nearby hospitals and services.',
    },
  ];

  final List<Map<String, dynamic>> _emergency = [
    {
      'icon': Icons.emergency_rounded,
      'color': AppColors.emergencyRed,
      'title': 'National Ambulance',
      'contact': '108',
      'sub': 'Free · Available 24/7 across India',
    },
    {
      'icon': Icons.local_police_rounded,
      'color': AppColors.medicalBlue,
      'title': 'Police',
      'contact': '100',
      'sub': 'Law enforcement emergency',
    },
    {
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFFF6D00),
      'title': 'Fire Brigade',
      'contact': '101',
      'sub': 'Fire & rescue services',
    },
    {
      'icon': Icons.favorite_rounded,
      'color': Color(0xFFEC407A),
      'title': 'Women Helpline',
      'contact': '1091',
      'sub': 'Women safety emergency',
    },
  ];

  final List<Map<String, dynamic>> _support = [
    {
      'icon': Icons.headset_mic_rounded,
      'color': AppColors.accentGreen,
      'title': 'Customer Care',
      'contact': '+91 1800 123 4567',
      'sub': '24/7 · Toll free',
    },
    {
      'icon': Icons.email_rounded,
      'color': AppColors.accentPurple,
      'title': 'Email Support',
      'contact': 'support@pulseone.in',
      'sub': 'Response within 2 hours',
    },
    {
      'icon': Icons.chat_bubble_rounded,
      'color': Color(0xFF26C6DA),
      'title': 'Live Chat',
      'contact': 'Start Chat',
      'sub': 'Average wait: 2 min',
    },
  ];

  final List<Map<String, dynamic>> _quickLinks = [
    {'label': 'Privacy Policy',
      'icon': Icons.privacy_tip_outlined},
    {'label': 'Terms of Service',
      'icon': Icons.article_outlined},
    {'label': 'Refund Policy',
      'icon': Icons.currency_rupee_rounded},
    {'label': 'Rate PulseOne',
      'icon': Icons.star_outline_rounded},
    {'label': 'Report an Issue',
      'icon': Icons.bug_report_outlined},
    {'label': 'About Us',
      'icon': Icons.info_outline_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final txtPri  = context.textPrimary;
    final txtMut  = context.textMuted;
    final elevated = context.bgElevated;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Help & Support',
            style: TextStyle(color: txtPri)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            _sectionTitle('Emergency Contacts', txtPri),
            const SizedBox(height: 12),
            ..._emergency.map(
                    (e) => _contactCard(context, e)),

            const SizedBox(height: 24),
            _sectionTitle('PulseOne Support', txtPri),
            const SizedBox(height: 12),
            ..._support.map(
                    (s) => _contactCard(context, s)),

            const SizedBox(height: 24),
            _sectionTitle(
                'Frequently Asked Questions', txtPri),
            const SizedBox(height: 12),
            ..._faqs.asMap().entries.map((e) =>
                _faqTile(context, e.key,
                    e.value['q']!, e.value['a']!)),

            const SizedBox(height: 24),
            _sectionTitle('Quick Links', txtPri),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _quickLinks
                  .map((l) => _quickLink(
                  context, l['label'], l['icon']))
                  .toList(),
            ),

            const SizedBox(height: 32),
            Center(
              child: Column(children: [
                Text('PulseOne v1.0.0',
                    style: TextStyle(
                      color: txtMut,
                      fontSize: 12,
                    )),
                const SizedBox(height: 4),
                Text('Emergency care at your fingertips',
                    style: TextStyle(
                      color: txtMut,
                      fontSize: 11,
                    )),
              ]),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _contactCard(BuildContext context,
      Map<String, dynamic> c) {
    final Color color = c['color'] as Color;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtMut = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: color.withOpacity(0.2)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(c['icon'] as IconData,
              color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(c['title'],
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 2),
              Text(c['sub'],
                  style: TextStyle(
                    color: txtMut,
                    fontSize: 11,
                  )),
            ],
          ),
        ),
        GestureDetector(
          onTap: () =>
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(
                content:
                Text('Contacting ${c['contact']}…'),
                backgroundColor: color,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              )),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: color.withOpacity(0.3)),
            ),
            child: Text(c['contact'],
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                )),
          ),
        ),
      ]),
    );
  }

  Widget _faqTile(BuildContext context, int index,
      String question, String answer) {
    final bool isOpen = _openFaq == index;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOpen
              ? AppColors.medicalBlue.withOpacity(0.35)
              : txtMut.withOpacity(0.15),
          width: isOpen ? 1.5 : 1,
        ),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() =>
              _openFaq = isOpen ? null : index),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Expanded(
                    child: Text(question,
                        style: TextStyle(
                          color: isOpen
                              ? AppColors.medicalBlue
                              : txtPri,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        )),
                  ),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration:
                    const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isOpen
                          ? AppColors.medicalBlue
                          : txtMut,
                      size: 20,
                    ),
                  ),
                ]),
              ),
            ),
            if (isOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    14, 0, 14, 14),
                child: Text(answer,
                    style: TextStyle(
                      color: txtSec,
                      fontSize: 13,
                      height: 1.5,
                    )),
              ),
          ],
        ),
      ),
    );
  }

  Widget _quickLink(BuildContext context,
      String label, IconData icon) {
    final card   = context.bgCard;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return GestureDetector(
      onTap: () =>
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$label coming soon'),
                backgroundColor: context.bgElevated,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              )),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: txtMut.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: txtSec, size: 14),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  color: txtSec,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t, Color color) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(t,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            )),
      );
}