import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'service_booking_screen.dart';

class VideoConsultationScreen extends StatefulWidget {
  final Position? userPosition;
  const VideoConsultationScreen(
      {super.key, this.userPosition});
  @override
  State<VideoConsultationScreen> createState() =>
      _VideoConsultationScreenState();
}

class _VideoConsultationScreenState
    extends State<VideoConsultationScreen> {
  String _selectedSpec = 'All';
  String _searchQuery  = '';

  final List<String> _specialties = [
    'All', 'General', 'Cardiology', 'Dermatology',
    'Orthopedics', 'Gynecology', 'Pediatrics',
    'Neurology', 'Psychiatry', 'ENT',
  ];

  final List<Map<String, dynamic>> _doctors = [
    {
      'name': 'Dr. Ananya Bose',
      'spec': 'Cardiology',
      'exp': 14,
      'rating': 4.9,
      'fee': 500,
      'wait': '5 min',
      'available': true,
      'langs': ['Bengali', 'English', 'Hindi'],
      'consults': 1820,
      'about': 'Senior cardiologist with expertise in '
          'interventional cardiology and heart failure management.',
    },
    {
      'name': 'Dr. Rahul Sharma',
      'spec': 'General',
      'exp': 8,
      'rating': 4.7,
      'fee': 300,
      'wait': 'Now',
      'available': true,
      'langs': ['Hindi', 'English'],
      'consults': 3400,
      'about': 'General physician specializing in preventive '
          'care, diabetes management and common infections.',
    },
    {
      'name': 'Dr. Priya Nair',
      'spec': 'Dermatology',
      'exp': 10,
      'rating': 4.8,
      'fee': 450,
      'wait': '12 min',
      'available': true,
      'langs': ['English', 'Malayalam', 'Hindi'],
      'consults': 2100,
      'about': 'Consultant dermatologist specializing in '
          'acne, eczema, hair loss and cosmetic procedures.',
    },
    {
      'name': 'Dr. Suresh Patel',
      'spec': 'Orthopedics',
      'exp': 18,
      'rating': 4.9,
      'fee': 700,
      'wait': '20 min',
      'available': false,
      'langs': ['Gujarati', 'Hindi', 'English'],
      'consults': 4200,
      'about': 'Senior orthopedic surgeon with expertise '
          'in joint replacement and sports injuries.',
    },
    {
      'name': 'Dr. Meera Reddy',
      'spec': 'Gynecology',
      'exp': 12,
      'rating': 4.8,
      'fee': 600,
      'wait': '8 min',
      'available': true,
      'langs': ['Telugu', 'English', 'Hindi'],
      'consults': 2800,
      'about': 'Gynecologist and obstetrician specializing '
          'in high-risk pregnancy and infertility.',
    },
    {
      'name': 'Dr. Arjun Das',
      'spec': 'Pediatrics',
      'exp': 9,
      'rating': 4.6,
      'fee': 400,
      'wait': 'Now',
      'available': true,
      'langs': ['Bengali', 'English'],
      'consults': 1500,
      'about': 'Pediatrician specializing in newborn care, '
          'vaccinations and child development.',
    },
    {
      'name': 'Dr. Kavita Joshi',
      'spec': 'Psychiatry',
      'exp': 11,
      'rating': 4.8,
      'fee': 650,
      'wait': '15 min',
      'available': true,
      'langs': ['Hindi', 'English', 'Marathi'],
      'consults': 1200,
      'about': 'Psychiatrist specializing in anxiety, '
          'depression and stress management therapy.',
    },
    {
      'name': 'Dr. Siddharth Menon',
      'spec': 'Neurology',
      'exp': 16,
      'rating': 4.9,
      'fee': 800,
      'wait': '25 min',
      'available': false,
      'langs': ['Malayalam', 'English', 'Hindi'],
      'consults': 3600,
      'about': 'Senior neurologist specializing in '
          'epilepsy, migraine and stroke management.',
    },
    {
      'name': 'Dr. Fatima Khan',
      'spec': 'ENT',
      'exp': 7,
      'rating': 4.7,
      'fee': 380,
      'wait': 'Now',
      'available': true,
      'langs': ['Urdu', 'Hindi', 'English'],
      'consults': 980,
      'about': 'ENT specialist with expertise in sinusitis, '
          'hearing loss and voice disorders.',
    },
  ];

  List<Map<String, dynamic>> get _filtered {
    return _doctors.where((d) {
      final matchSpec = _selectedSpec == 'All' ||
          d['spec'] == _selectedSpec;
      final matchSearch = _searchQuery.isEmpty ||
          (d['name'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (d['spec'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      return matchSpec && matchSearch;
    }).toList();
  }

  List<Map<String, dynamic>> get _availableFirst {
    final list = List<Map<String, dynamic>>.from(
        _filtered);
    list.sort((a, b) {
      final aA = a['available'] as bool;
      final bA = b['available'] as bool;
      if (aA && !bA) return -1;
      if (!aA && bA) return 1;
      return 0;
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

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
        title: Text('Video Consultation',
            style: TextStyle(color: txtPri)),
      ),
      body: Column(children: [

        // Top banner
        Container(
          margin: const EdgeInsets.fromLTRB(
              16, 4, 16, 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [
                  Color(0xFF091A0F),
                  Color(0xFF0D2A14)
                ]),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppColors.accentGreen
                    .withOpacity(0.2)),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentGreen
                    .withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                  Icons.video_call_rounded,
                  color: AppColors.accentGreen,
                  size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text('Consult from anywhere',
                      style: TextStyle(
                        color: txtPri,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 2),
                  Text(
                    'Talk to certified doctors via '
                        'secure video call · No travel needed',
                    style: TextStyle(
                      color: txtSec,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentGreen
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.accentGreen
                        .withOpacity(0.3)),
              ),
              child: Column(children: [
                Text(
                  '${_doctors.where((d) => d['available'] == true).length}',
                  style: const TextStyle(
                    color: AppColors.accentGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text('online',
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    )),
              ]),
            ),
          ]),
        ),

        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(
              16, 0, 16, 10),
          child: TextField(
            style: TextStyle(color: txtPri),
            onChanged: (v) =>
                setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText:
              'Search doctor or specialty…',
              prefixIcon: const Icon(
                  Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: Icon(Icons.clear_rounded,
                    color: txtMut),
                onPressed: () => setState(
                        () => _searchQuery = ''),
              )
                  : null,
            ),
          ),
        ),

        // Specialty filter
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
                horizontal: 16),
            itemCount: _specialties.length,
            itemBuilder: (_, i) {
              final sel =
                  _specialties[i] == _selectedSpec;
              return GestureDetector(
                onTap: () => setState(() =>
                _selectedSpec = _specialties[i]),
                child: AnimatedContainer(
                  duration: const Duration(
                      milliseconds: 180),
                  margin: const EdgeInsets.only(
                      right: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.accentGreen
                        : surface,
                    borderRadius:
                    BorderRadius.circular(20),
                    border: Border.all(
                      color: sel
                          ? AppColors.accentGreen
                          : txtMut.withOpacity(0.2),
                    ),
                  ),
                  child: Text(_specialties[i],
                      style: TextStyle(
                        color: sel
                            ? Colors.black87
                            : txtSec,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      )),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // Results count
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 16),
          child: Row(children: [
            Text(
              '${_availableFirst.length} doctors found',
              style: TextStyle(
                color: txtSec,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            Icon(Icons.sort_rounded,
                color: txtMut, size: 14),
            const SizedBox(width: 4),
            Text('Available first',
                style: TextStyle(
                  color: txtMut,
                  fontSize: 11,
                )),
          ]),
        ),

        const SizedBox(height: 8),

        // Doctor list
        Expanded(
          child: _availableFirst.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded,
                    color: txtMut, size: 52),
                const SizedBox(height: 12),
                Text('No doctors found',
                    style: TextStyle(
                      color: txtSec,
                      fontSize: 15,
                    )),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(
                16, 0, 16, 24),
            itemCount: _availableFirst.length,
            itemBuilder: (_, i) => _doctorCard(
                context, _availableFirst[i]),
          ),
        ),
      ]),
    );
  }

  Widget _doctorCard(BuildContext context,
      Map<String, dynamic> d) {
    final bool avail = d['available'] as bool;
    final List<String> langs =
    List<String>.from(d['langs'] as List);
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: avail
              ? AppColors.accentGreen.withOpacity(0.2)
              : txtMut.withOpacity(0.1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [

          Row(children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: surface,
                  child: Text(
                    (d['name'] as String)
                        .split(' ')[1][0],
                    style: TextStyle(
                      color: avail
                          ? AppColors.accentGreen
                          : txtMut,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (avail)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: card, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(d['name'],
                      style: TextStyle(
                        color: txtPri,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 2),
                  Text(
                    '${d['spec']} · ${d['exp']} yrs exp',
                    style: TextStyle(
                        color: txtSec, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.accentAmber,
                        size: 13),
                    const SizedBox(width: 3),
                    Text('${d['rating']}',
                        style: TextStyle(
                            color: txtSec,
                            fontSize: 12)),
                    const SizedBox(width: 8),
                    Text('·',
                        style: TextStyle(
                            color: txtMut)),
                    const SizedBox(width: 8),
                    Text(
                      '${d['consults']}+ consults',
                      style: TextStyle(
                          color: txtMut,
                          fontSize: 11),
                    ),
                  ]),
                ],
              ),
            ),
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.end,
              children: [
                Text('₹${d['fee']}',
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    )),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: avail
                        ? AppColors.accentGreen
                        .withOpacity(0.12)
                        : txtMut.withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(6),
                  ),
                  child: Text(
                    avail
                        ? 'Wait: ${d['wait']}'
                        : 'Offline',
                    style: TextStyle(
                      color: avail
                          ? AppColors.accentGreen
                          : txtMut,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ]),

          const SizedBox(height: 10),

          Text(d['about'],
              style: TextStyle(
                color: txtSec,
                fontSize: 12,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),

          const SizedBox(height: 10),

          Row(children: [
            Icon(Icons.language_rounded,
                color: txtMut, size: 13),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                langs.join(' · '),
                style: TextStyle(
                    color: txtMut, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),

          const SizedBox(height: 14),

          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 15),
                label: const Text('Chat'),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                  AppColors.medicalBlue,
                  side: BorderSide(
                      color: avail
                          ? AppColors.medicalBlue
                          : txtMut.withOpacity(0.3)),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 10),
                ),
                onPressed: avail
                    ? () => ScaffoldMessenger.of(
                    context)
                    .showSnackBar(SnackBar(
                  content: Text(
                      'Opening chat with '
                          '${d['name']}…'),
                  backgroundColor:
                  AppColors.medicalBlue,
                  behavior:
                  SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          12)),
                  margin:
                  const EdgeInsets.all(16),
                ))
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: avail
                        ? AppColors.greenGradient
                        : [txtMut, txtMut],
                  ),
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child: ElevatedButton.icon(
                  icon: const Icon(
                      Icons.video_call_rounded,
                      size: 18),
                  label: Text(avail
                      ? 'Start Video Call'
                      : 'Unavailable'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10)),
                    padding:
                    const EdgeInsets.symmetric(
                        vertical: 10),
                  ),
                  onPressed: avail
                      ? () =>
                      _showCallConfirmation(
                          context, d)
                      : null,
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  void _showCallConfirmation(BuildContext context,
      Map<String, dynamic> d) {
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    showModalBottomSheet(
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
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),

            Row(children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: surface,
                child: Text(
                  (d['name'] as String)
                      .split(' ')[1][0],
                  style: const TextStyle(
                    color: AppColors.accentGreen,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(d['name'],
                      style: TextStyle(
                        color: txtPri,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      )),
                  Text(
                    '${d['spec']} · '
                        '₹${d['fee']} / session',
                    style: TextStyle(
                        color: txtSec, fontSize: 13),
                  ),
                ],
              ),
            ]),

            const SizedBox(height: 20),

            Row(children: [
              _infoChip(context,
                  Icons.access_time_rounded,
                  'Wait: ${d['wait']}',
                  AppColors.accentGreen),
              const SizedBox(width: 10),
              _infoChip(context,
                  Icons.lock_rounded,
                  'End-to-end encrypted',
                  AppColors.medicalBlue),
            ]),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: AppColors.greenGradient),
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ServiceBookingScreen(
                              args: ServiceBookingArgs(
                                serviceType:
                                'Video Consultation',
                                serviceName: d['name'],
                                serviceDetail:
                                '${d['spec']} · '
                                    '₹${d['fee']}/session',
                                bookingFee: 99,
                                location:
                                'Online · Video Call',
                              ),
                            ),
                      ),
                    );
                  },
                  icon: const Icon(
                      Icons.video_call_rounded,
                      size: 20),
                  label: Text(
                      'Connect to ${d['name']}'),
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
                ),
              ),
            ),

            const SizedBox(height: 10),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: TextStyle(color: txtSec)),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(BuildContext context, IconData icon,
      String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border:
          Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}