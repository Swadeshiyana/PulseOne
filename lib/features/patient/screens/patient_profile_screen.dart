import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'patient_global_state.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../state/theme_provider.dart';
import '../../../features/auth/services/auth_service.dart';
import 'user_history_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});
  @override
  State<PatientProfileScreen> createState() =>
      _PatientProfileScreenState();
}

class _PatientProfileScreenState
    extends State<PatientProfileScreen> {
  String userName   = '';
  String userEmail  = '';
  String userPhone  = '';
  String bloodGroup = '';
  bool   _loading   = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ── Load profile + pulse points from Firestore ────
  Future<void> _loadProfile() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists && mounted) {
        final data = doc.data()!;
        setState(() {
          userName   = data['name']       ?? 'User';
          userEmail  = data['email']      ?? '';
          userPhone  = data['phone']      ?? '';
          bloodGroup = data['bloodGroup'] ?? 'O+';
          _loading   = false;
        });
        // Sync pulse rewards
        globalPulseRewards.value =
        (data['pulsePoints'] ?? 0) as int;
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('=== PROFILE LOAD ERROR: $e ===');
      setState(() => _loading = false);
    }
  }

  // ── Save edited profile to Firestore ──────────────
  Future<void> _updateProfile(String name,
      String email, String phone, String bg) async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'name':       name,
        'email':      email,
        'phone':      phone,
        'bloodGroup': bg,
      });

      if (mounted) {
        setState(() {
          userName   = name;
          userEmail  = email;
          userPhone  = phone;
          bloodGroup = bg;
        });
      }
    } catch (e) {
      debugPrint('=== PROFILE UPDATE ERROR: $e ===');
    }
  }

  // ── Logout ────────────────────────────────────────
  Future<void> _logout() async {
    await AuthService.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
          context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    if (_loading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(
          child: CircularProgressIndicator(
              color: AppColors.emergencyRed),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [

            // ── Header ─────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                  20, 24, 20, 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0D1B2A),
                    Color(0xFF1A2744)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(children: [
                Row(children: [
                  IconButton(
                    icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: txtPri,
                        size: 20),
                    onPressed: () =>
                        Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text('My Profile',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        )),
                  ),
                  const SizedBox(width: 48),
                ]),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.medicalBlue,
                        width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: surface,
                    child: Text(
                      userName.isNotEmpty
                          ? userName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        color: AppColors.medicalBlue,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  userName.isEmpty ? 'User' : userName,
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userPhone.isEmpty
                      ? 'No phone added'
                      : userPhone,
                  style: TextStyle(
                    color: txtSec,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.emergencyRed
                        .withOpacity(0.15),
                    borderRadius:
                    BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.emergencyRed
                            .withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                          Icons.bloodtype_rounded,
                          color: AppColors.emergencyRed,
                          size: 14),
                      const SizedBox(width: 5),
                      Text(
                        'Blood Group: '
                            '${bloodGroup.isEmpty ? 'Not set' : bloodGroup}',
                        style: const TextStyle(
                          color: AppColors.emergencyRed,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),

            // ── Rewards card ────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  16, 20, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius:
                  BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.accentAmber
                          .withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentAmber
                          .withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber
                          .withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                        Icons.stars_rounded,
                        color: AppColors.accentAmber,
                        size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text('Pulse Rewards',
                            style: TextStyle(
                              color: txtSec,
                              fontSize: 13,
                              fontWeight:
                              FontWeight.w600,
                            )),
                        ValueListenableBuilder<int>(
                          valueListenable:
                          globalPulseRewards,
                          builder: (_, pts, __) =>
                              Text(
                                '$pts Points',
                                style: const TextStyle(
                                  color:
                                  AppColors.accentAmber,
                                  fontSize: 24,
                                  fontWeight:
                                  FontWeight.w900,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.end,
                    children: [
                      const Text('+50',
                          style: TextStyle(
                            color: AppColors.accentGreen,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          )),
                      Text('per ambulance',
                          style: TextStyle(
                            color: txtMut,
                            fontSize: 10,
                          )),
                      const SizedBox(height: 4),
                      const Text('+20',
                          style: TextStyle(
                            color: AppColors.accentGreen,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          )),
                      Text('per cab ride',
                          style: TextStyle(
                            color: txtMut,
                            fontSize: 10,
                          )),
                    ],
                  ),
                ]),
              ),
            ),

            // ── Menu items ──────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _menuTile(
                  context,
                  Icons.edit_rounded,
                  AppColors.medicalBlue,
                  'Edit Personal Details',
                      () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          _EditProfileScreen(
                            name:      userName,
                            email:     userEmail,
                            phone:     userPhone,
                            bg:        bloodGroup,
                            onSave:    _updateProfile,
                          ),
                    ),
                  ),
                ),
                _menuTile(
                  context,
                  Icons.history_rounded,
                  AppColors.accentPurple,
                  'Previous Orders & Records',
                      () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                        const UserHistoryScreen()),
                  ),
                ),
                _menuTile(
                  context,
                  Icons.local_offer_rounded,
                  AppColors.accentAmber,
                  'Offers & Discounts',
                      () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                        const _OffersScreen()),
                  ),
                ),
                _menuTile(
                  context,
                  Icons.monitor_heart_rounded,
                  AppColors.accentGreen,
                  'Health Tracker',
                      () => ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(
                    content: Text(
                        'Health Tracker coming soon'),
                  )),
                ),
                const SizedBox(height: 8),
                Divider(color: context.divider),
                const SizedBox(height: 8),

                // ── Theme toggle ──────────────────
                Consumer<ThemeProvider>(
                  builder: (ctx, tp, _) {
                    final tileCard  = ctx.bgCard;
                    final tileTxtPri = ctx.textPrimary;

                    return GestureDetector(
                      onTap: tp.toggleTheme,
                      child: Container(
                        margin: const EdgeInsets.only(
                            bottom: 10),
                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14),
                        decoration: BoxDecoration(
                          color: tileCard,
                          borderRadius:
                          BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors
                                  .accentAmber
                                  .withOpacity(0.3)),
                        ),
                        child: Row(children: [
                          Container(
                            padding:
                            const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors
                                  .accentAmber
                                  .withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              tp.isDark
                                  ? Icons
                                  .light_mode_rounded
                                  : Icons
                                  .dark_mode_rounded,
                              color:
                              AppColors.accentAmber,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              tp.isDark
                                  ? 'Switch to Light Mode'
                                  : 'Switch to Dark Mode',
                              style: TextStyle(
                                color: tileTxtPri,
                                fontSize: 14,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: !tp.isDark,
                            onChanged: (_) =>
                                tp.toggleTheme(),
                            activeColor:
                            AppColors.accentAmber,
                            inactiveThumbColor:
                            AppColors.medicalBlue,
                            inactiveTrackColor:
                            AppColors.medicalBlue
                                .withOpacity(0.3),
                          ),
                        ]),
                      ),
                    );
                  },
                ),

                _menuTile(
                  context,
                  Icons.logout_rounded,
                  AppColors.emergencyRed,
                  'Logout',
                  _logout,
                  isDestructive: true,
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _menuTile(
      BuildContext context,
      IconData icon,
      Color color,
      String title,
      VoidCallback onTap, {
        bool isDestructive = false,
      }) {
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtMut = context.textMuted;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isDestructive
                  ? AppColors.emergencyRed
                  .withOpacity(0.2)
                  : txtMut.withOpacity(0.15)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title,
                style: TextStyle(
                  color: isDestructive
                      ? AppColors.emergencyRed
                      : txtPri,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                )),
          ),
          Icon(Icons.arrow_forward_ios_rounded,
              color: txtMut, size: 14),
        ]),
      ),
    );
  }
}

// ── Edit Profile ──────────────────────────────────────
class _EditProfileScreen extends StatefulWidget {
  final String name, email, phone, bg;
  final Future<void> Function(
      String, String, String, String) onSave;

  const _EditProfileScreen({
    required this.name,
    required this.email,
    required this.phone,
    required this.bg,
    required this.onSave,
  });

  @override
  State<_EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<_EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  String? _bg;
  bool    _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl  = TextEditingController(text: widget.name);
    _emailCtrl = TextEditingController(text: widget.email);
    _phoneCtrl = TextEditingController(text: widget.phone);
    _bg        = widget.bg;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Widget _field(
      BuildContext context,
      String label,
      TextEditingController ctrl,
      IconData icon,
      ) {
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final border  = context.cardBorder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        style: TextStyle(color: txtPri),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.medicalBlue,
                width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final surface = context.bgSurface;
    final elevated = context.bgElevated;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final border  = context.cardBorder;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Edit Details',
            style: TextStyle(color: txtPri)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _field(context, 'Full Name', _nameCtrl,
              Icons.person_outline_rounded),
          _field(context, 'Phone Number', _phoneCtrl,
              Icons.phone_outlined),
          _field(context, 'Email Address', _emailCtrl,
              Icons.email_outlined),
          DropdownButtonFormField<String>(
            value: _bg,
            dropdownColor: elevated,
            style: TextStyle(color: txtPri),
            decoration: InputDecoration(
              labelText: 'Blood Group',
              labelStyle: TextStyle(color: txtSec),
              prefixIcon: const Icon(
                  Icons.bloodtype_outlined,
                  color: AppColors.emergencyRed),
              filled: true,
              fillColor: surface,
              border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(14),
                  borderSide:
                  BorderSide(color: border)),
              enabledBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(14),
                  borderSide:
                  BorderSide(color: border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.medicalBlue,
                      width: 1.5)),
            ),
            items: [
              'A+', 'A-', 'B+', 'B-',
              'O+', 'O-', 'AB+', 'AB-'
            ]
                .map((v) => DropdownMenuItem(
                value: v,
                child: Text(v,
                    style:
                    TextStyle(color: txtPri))))
                .toList(),
            onChanged: (v) =>
                setState(() => _bg = v),
          ),
          const SizedBox(height: 28),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                  colors: AppColors.emergencyGradient),
            ),
            child: ElevatedButton(
              onPressed: _saving
                  ? null
                  : () async {
                setState(() => _saving = true);
                await widget.onSave(
                  _nameCtrl.text,
                  _emailCtrl.text,
                  _phoneCtrl.text,
                  _bg ?? 'O+',
                );
                if (mounted) {
                  setState(() => _saving = false);
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(
                    content: Text(
                        'Profile updated!'),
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
                  ));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(
                    vertical: 15),
              ),
              child: _saving
                  ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2)
                  : const Text('Save Changes',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Offers screen ─────────────────────────────────────
class _OffersScreen extends StatelessWidget {
  const _OffersScreen();

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    final offers = [
      {
        'code': 'PULSEFIRST',
        'desc': '50% off your first ambulance booking.',
        'color': AppColors.emergencyRed,
      },
      {
        'code': 'REWARD100',
        'desc':
        'Redeem 100 Pulse Points for a free cab ride.',
        'color': AppColors.accentAmber,
      },
      {
        'code': 'HEALTH20',
        'desc':
        'Flat 20% off on all ALS ambulance rides.',
        'color': AppColors.medicalBlue,
      },
      {
        'code': 'LABFREE',
        'desc':
        'Free home pickup on your first lab test.',
        'color': AppColors.accentPurple,
      },
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Offers & Discounts',
            style: TextStyle(color: txtPri)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: offers.map((o) {
          final Color c = o['color'] as Color;
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              border: Border(
                  left: BorderSide(color: c, width: 4)),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(o['code'] as String,
                        style: TextStyle(
                          color: c,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        )),
                    GestureDetector(
                      onTap: () =>
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(
                            content: Text(
                                '${o['code']} copied!'),
                            backgroundColor: c,
                            behavior:
                            SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                    12)),
                            margin:
                            const EdgeInsets.all(16),
                          )),
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5),
                        decoration: BoxDecoration(
                          color: c.withOpacity(0.12),
                          borderRadius:
                          BorderRadius.circular(8),
                        ),
                        child: Row(children: [
                          Icon(Icons.copy_rounded,
                              color: c, size: 12),
                          const SizedBox(width: 4),
                          Text('Copy',
                              style: TextStyle(
                                color: c,
                                fontSize: 11,
                                fontWeight:
                                FontWeight.w700,
                              )),
                        ]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(o['desc'] as String,
                    style: TextStyle(
                      color: txtSec,
                      fontSize: 13,
                    )),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}