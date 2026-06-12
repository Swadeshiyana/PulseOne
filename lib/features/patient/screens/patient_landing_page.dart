import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import '../../../ui/widgets/live_pulse_icon.dart';
import 'instant_booking_map.dart';
import 'manual_location_search.dart';
import 'patient_profile_screen.dart';
import 'hospital_beds_screen.dart';
import 'lab_tests_screen.dart';
import 'video_consultation_screen.dart';
import 'doctor_home_visit_screen.dart';
import 'appointment_booking_screen.dart';
import 'special_care_screen.dart';
import 'help_support_screen.dart';

class PatientLandingPage extends StatefulWidget {
  const PatientLandingPage({super.key});
  @override
  State<PatientLandingPage> createState() =>
      _PatientLandingPageState();
}

class _PatientLandingPageState
    extends State<PatientLandingPage> {
  Position? _position;
  String _address = 'Tap to detect location';
  bool   _loading = false;
  bool   _gpsOff  = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation(
      {bool prompt = false}) async {
    setState(() {
      _loading = true;
      _gpsOff  = false;
    });

    bool enabled =
    await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      setState(() {
        _address = 'GPS is off — tap to enable';
        _loading = false;
        _gpsOff  = true;
      });
      if (prompt && mounted) await _promptGPS();
      return;
    }

    LocationPermission perm =
    await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      setState(() {
        _address = 'Location permission denied';
        _loading = false;
      });
      return;
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      final marks = await placemarkFromCoordinates(
          pos.latitude, pos.longitude);
      final p = marks.first;
      if (mounted) {
        setState(() {
          _position = pos;
          _address  = '${p.street}, ${p.locality}';
          _loading  = false;
          _gpsOff   = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _address = 'Could not fetch address';
          _loading = false;
        });
      }
    }
  }

  Future<void> _promptGPS() async {
    // Capture colors before async gap
    final card   = context.bgCard;
    final txtMut = context.textMuted;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    await showModalBottomSheet(
      context: context,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: txtMut,
                  borderRadius:
                  BorderRadius.circular(10)),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.emergencyRed
                    .withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                  Icons.location_off_rounded,
                  color: AppColors.emergencyRed,
                  size: 40),
            ),
            const SizedBox(height: 16),
            Text('GPS is turned off',
                style: TextStyle(
                  color: txtPri,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 8),
            Text(
              'Enable GPS to find hospitals, '
                  'labs and doctors near you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: txtSec, fontSize: 14),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(14),
                  gradient: const LinearGradient(
                      colors:
                      AppColors.emergencyGradient),
                ),
                child: ElevatedButton.icon(
                  icon: const Icon(
                      Icons.my_location_rounded),
                  label: const Text('Enable GPS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                    padding:
                    const EdgeInsets.symmetric(
                        vertical: 14),
                  ),
                  onPressed: () async {
                    await Geolocator
                        .openLocationSettings();
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                    await _fetchLocation();
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.search_rounded,
                  color: AppColors.medicalBlue),
              label: const Text(
                  'Search location manually',
                  style: TextStyle(
                      color: AppColors.medicalBlue)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                    color: AppColors.medicalBlue),
                shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(
                    vertical: 12),
                minimumSize:
                const Size(double.infinity, 0),
              ),
              onPressed: () async {
                Navigator.pop(context);
                final Position? manual =
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                      const ManualLocationSearch()),
                );
                if (manual != null && mounted) {
                  setState(() {
                    _position = manual;
                    _gpsOff  = false;
                    _loading = true;
                  });
                  try {
                    final marks =
                    await placemarkFromCoordinates(
                        manual.latitude,
                        manual.longitude);
                    final p = marks.first;
                    if (mounted) {
                      setState(() {
                        _address =
                        '${p.street}, ${p.locality}';
                        _loading = false;
                      });
                    }
                  } catch (_) {
                    if (mounted) {
                      setState(() {
                        _address = 'Location set';
                        _loading = false;
                      });
                    }
                  }
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openManualSearch() async {
    final Position? pos = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
          const ManualLocationSearch()),
    );
    if (pos != null && mounted) {
      setState(() {
        _position = pos;
        _loading  = true;
        _gpsOff   = false;
      });
      try {
        final marks = await placemarkFromCoordinates(
            pos.latitude, pos.longitude);
        final p = marks.first;
        if (mounted) {
          setState(() {
            _address =
            '${p.street}, ${p.locality}';
            _loading = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _address = 'Location set';
            _loading = false;
          });
        }
      }
    }
  }

  List<Map<String, dynamic>> get _services => [
    {
      'title': 'Hospital Beds',
      'sub': 'Emergency & regular availability',
      'icon': Icons.bed_rounded,
      'color': AppColors.medicalBlue,
      'bg': const Color(0xFF0D2137),
      'badge': null,
      'screen':
      HospitalBedsScreen(userPosition: _position),
    },
    {
      'title': 'Lab Tests',
      'sub': 'Book tests & home pickup',
      'icon': Icons.biotech_rounded,
      'color': AppColors.accentPurple,
      'bg': const Color(0xFF1A1030),
      'badge': 'NEW',
      'screen':
      LabTestsScreen(userPosition: _position),
    },
    {
      'title': 'Video Consult',
      'sub': 'Talk to a doctor now',
      'icon': Icons.video_call_rounded,
      'color': AppColors.accentGreen,
      'bg': const Color(0xFF091A0F),
      'badge': 'LIVE',
      'screen': VideoConsultationScreen(
          userPosition: _position),
    },
    {
      'title': 'Doctor at Home',
      'sub': 'Doctor visits your doorstep',
      'icon': Icons.medical_services_outlined,
      'color': AppColors.accentAmber,
      'bg': const Color(0xFF1F1800),
      'badge': null,
      'screen': DoctorHomeVisitScreen(
          userPosition: _position),
    },
    {
      'title': 'Appointments',
      'sub': 'Book clinic & hospital visits',
      'icon': Icons.calendar_month_rounded,
      'color': const Color(0xFF26C6DA),
      'bg': const Color(0xFF051518),
      'badge': null,
      'screen': AppointmentBookingScreen(
          userPosition: _position),
    },
    {
      'title': 'Special Care',
      'sub': 'Pregnancy & elderly care plans',
      'icon': Icons.favorite_rounded,
      'color': const Color(0xFFEC407A),
      'bg': const Color(0xFF1A0510),
      'badge': 'CARE',
      'screen':
      SpecialCareScreen(userPosition: _position),
    },
    {
      'title': 'Help & Support',
      'sub': 'Customer care & emergency contacts',
      'icon': Icons.support_agent_rounded,
      'color': AppColors.textSecondary,
      'bg': const Color(0xFF1C2333),
      'badge': '24/7',
      'screen': const HelpSupportScreen(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
                child: _buildHeader(context)),
            SliverToBoxAdapter(
                child:
                _buildEmergencyButton(context)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  16, 0, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Healthcare Services',
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        )),
                    Text(
                        '${_services.length} services',
                        style: TextStyle(
                          color: txtSec,
                          fontSize: 12,
                        )),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  16, 8, 16, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                      (_, i) =>
                      _serviceCard(context, _services[i]),
                  childCount: _services.length,
                ),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    return Container(
      padding:
      const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const LivePulseIcon(size: 42),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text('PulseOne',
                        style: TextStyle(
                          color: txtPri,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        )),
                    Text('Your health companion',
                        style: TextStyle(
                          color: txtSec,
                          fontSize: 12,
                        )),
                  ],
                ),
              ]),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                      const PatientProfileScreen()),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.medicalBlue
                            .withOpacity(0.5),
                        width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: surface,
                    child: const Icon(
                        Icons.person_outline,
                        color: AppColors.medicalBlue,
                        size: 22),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Location bar
          GestureDetector(
            onTap: _gpsOff
                ? () => _promptGPS()
                : _openManualSearch,
            child: AnimatedContainer(
              duration:
              const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _gpsOff
                    ? AppColors.emergencyRed
                    .withOpacity(0.1)
                    : surface.withOpacity(0.8),
                borderRadius:
                BorderRadius.circular(14),
                border: Border.all(
                  color: _gpsOff
                      ? AppColors.emergencyRed
                      .withOpacity(0.4)
                      : AppColors.medicalBlue
                      .withOpacity(0.2),
                ),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.emergencyRed
                        .withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _gpsOff
                        ? Icons.location_off_rounded
                        : Icons.location_on_rounded,
                    color: AppColors.emergencyRed,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _loading
                      ? const SizedBox(
                      height: 14,
                      child:
                      LinearProgressIndicator(
                        color:
                        AppColors.medicalBlue,
                        backgroundColor:
                        Colors.transparent,
                      ))
                      : Text(
                      _address,
                      style: TextStyle(
                        color: _gpsOff
                            ? AppColors.emergencyRed
                            : txtPri,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                Row(children: [
                  if (_gpsOff)
                    GestureDetector(
                      onTap: () => _fetchLocation(
                          prompt: true),
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.emergencyRed
                              .withOpacity(0.15),
                          borderRadius:
                          BorderRadius.circular(8),
                          border: Border.all(
                              color:
                              AppColors.emergencyRed
                                  .withOpacity(0.4)),
                        ),
                        child: const Text('Enable GPS',
                            style: TextStyle(
                              color:
                              AppColors.emergencyRed,
                              fontSize: 11,
                              fontWeight:
                              FontWeight.w700,
                            )),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: _openManualSearch,
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5),
                        decoration: BoxDecoration(
                          color:
                          AppColors.medicalBlue
                              .withOpacity(0.15),
                          borderRadius:
                          BorderRadius.circular(8),
                        ),
                        child: const Text('Change',
                            style: TextStyle(
                              color:
                              AppColors.medicalBlue,
                              fontSize: 11,
                              fontWeight:
                              FontWeight.w700,
                            )),
                      ),
                    ),
                  if (!_gpsOff) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _fetchLocation(),
                      child: Container(
                        padding:
                        const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color:
                          AppColors.medicalBlue
                              .withOpacity(0.1),
                          borderRadius:
                          BorderRadius.circular(8),
                        ),
                        child: const Icon(
                            Icons.refresh_rounded,
                            color:
                            AppColors.medicalBlue,
                            size: 14),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () {
          if (_position != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InstantBookingMap(
                    userLocation: _position!),
              ),
            );
          } else if (_gpsOff) {
            _promptGPS();
          } else {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(
              content: Text('Waiting for location…'),
            ));
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
              vertical: 24, horizontal: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFB71C1C),
                Color(0xFFFF3B3B),
                Color(0xFFFF6B35),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.emergencyRed
                    .withOpacity(0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                  Icons.emergency_share_rounded,
                  color: Colors.white,
                  size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text('INSTANT EMERGENCY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      )),
                  const SizedBox(height: 4),
                  Text(
                    _position != null
                        ? 'Find nearest ambulance instantly'
                        : _gpsOff
                        ? 'Enable GPS to find ambulances'
                        : 'Detecting your location…',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white54,
                size: 16),
          ]),
        ),
      ),
    );
  }

  Widget _serviceCard(BuildContext context,
      Map<String, dynamic> s) {
    final Color color  = s['color'] as Color;
    final Color bg     = s['bg'] as Color;
    final Widget screen = s['screen'] as Widget;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtMut = context.textMuted;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: color.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: bg,
                      borderRadius:
                      BorderRadius.circular(12)),
                  child: Icon(
                      s['icon'] as IconData,
                      color: color,
                      size: 22),
                ),
                if (s['badge'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius:
                      BorderRadius.circular(6),
                    ),
                    child: Text(s['badge'],
                        style: TextStyle(
                          color: color,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        )),
                  ),
              ],
            ),
            const Spacer(),
            Text(s['title'],
                style: TextStyle(
                  color: txtPri,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 3),
            Text(s['sub'],
                style: TextStyle(
                  color: txtMut,
                  fontSize: 11,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}