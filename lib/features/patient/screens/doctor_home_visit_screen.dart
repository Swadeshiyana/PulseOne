import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'service_booking_screen.dart';
import 'places_service.dart';

class DoctorHomeVisitScreen extends StatefulWidget {
  final Position? userPosition;
  const DoctorHomeVisitScreen(
      {super.key, this.userPosition});
  @override
  State<DoctorHomeVisitScreen> createState() =>
      _DoctorHomeVisitScreenState();
}

class _DoctorHomeVisitScreenState
    extends State<DoctorHomeVisitScreen> {
  String   _selectedSpec = 'All';
  DateTime _selectedDate = DateTime.now();
  String   _selectedSlot = '';
  bool     _loading      = true;
  List<Map<String, dynamic>> _clinics = [];

  final List<String> _specs = [
    'All', 'General', 'Pediatrics', 'Geriatrics',
    'Physiotherapy', 'Nursing', 'Palliative',
  ];
  final List<String> _slots = [
    '8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM',
    '2:00 PM', '3:00 PM', '4:00 PM',  '6:00 PM',
  ];
  final List<String> _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  // Assign specialty based on index for variety
  static const _specList = [
    'General', 'Pediatrics', 'Geriatrics',
    'Physiotherapy', 'Nursing', 'Palliative',
  ];
  static const _feeBase = [800, 900, 1200, 700, 500, 600];
  static const _etaList = [
    '20 min', '30 min', '45 min',
    '35 min', '25 min', '40 min'
  ];

  @override
  void initState() {
    super.initState();
    _fetchClinics();
  }

  Future<void> _fetchClinics() async {
    if (widget.userPosition == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final results = await PlacesService
          .fetchClinics(widget.userPosition!);
      if (mounted) {
        // Enrich with specialty/fee/eta
        final enriched = results
            .asMap()
            .entries
            .map((e) {
          final idx = e.key % _specList.length;
          final seed =
          ((e.value['distance'] as double) * 10)
              .toInt();
          return {
            ...e.value,
            'spec':      _specList[idx],
            'exp':       5 + (seed % 15),
            'fee':       _feeBase[idx] + (seed * 20),
            'eta':       _etaList[idx],
            'available': seed % 3 != 0,
            'rating':    e.value['rating'],
          };
        })
            .toList();

        setState(() {
          _clinics = enriched;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered =>
      _selectedSpec == 'All'
          ? _clinics
          : _clinics
          .where((d) => d['spec'] == _selectedSpec)
          .toList();

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Doctor at Home',
            style: TextStyle(color: txtPri)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded,
                color: txtSec),
            onPressed: _fetchClinics,
          ),
        ],
      ),
      body: _loading
          ? const Center(
          child: CircularProgressIndicator(
              color: AppColors.accentAmber))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            // Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1F1800),
                      Color(0xFF2A2200)
                    ]),
                borderRadius:
                BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.accentAmber
                        .withOpacity(0.2)),
              ),
              child: Row(children: [
                Container(
                  padding:
                  const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber
                        .withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                      Icons
                          .medical_services_rounded,
                      color:
                      AppColors.accentAmber,
                      size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text('Doctor visits you',
                          style: TextStyle(
                            color: txtPri,
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w800,
                          )),
                      const SizedBox(height: 4),
                      Text(
                        widget.userPosition != null
                            ? '${_clinics.length}'
                            ' clinics found near you'
                            : 'Enable GPS for '
                            'nearby clinics',
                        style: TextStyle(
                          color: txtSec,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),

            // Date picker
            const SizedBox(height: 24),
            _label('Select Date', txtSec),
            const SizedBox(height: 10),
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                itemBuilder: (_, i) {
                  final day = DateTime.now()
                      .add(Duration(days: i));
                  final sel =
                      _selectedDate.day ==
                          day.day &&
                          _selectedDate.month ==
                              day.month;
                  return GestureDetector(
                    onTap: () => setState(
                            () => _selectedDate = day),
                    child: AnimatedContainer(
                      duration: const Duration(
                          milliseconds: 180),
                      width: 56,
                      margin: const EdgeInsets
                          .only(right: 8),
                      decoration: BoxDecoration(
                        gradient: sel
                            ? const LinearGradient(
                            colors: AppColors
                                .emergencyGradient)
                            : null,
                        color: sel ? null : card,
                        borderRadius:
                        BorderRadius.circular(
                            14),
                        border: Border.all(
                          color: sel
                              ? Colors.transparent
                              : txtMut
                              .withOpacity(
                              0.2),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                        children: [
                          Text(
                            _dayNames[
                            day.weekday - 1],
                            style: TextStyle(
                              color: sel
                                  ? Colors.white70
                                  : txtMut,
                              fontSize: 10,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text('${day.day}',
                              style: TextStyle(
                                color: sel
                                    ? Colors.white
                                    : txtPri,
                                fontSize: 18,
                                fontWeight:
                                FontWeight
                                    .w900,
                              )),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Time slots
            const SizedBox(height: 20),
            _label('Select Time Slot', txtSec),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _slots.map((s) {
                final sel = _selectedSlot == s;
                return GestureDetector(
                  onTap: () => setState(
                          () => _selectedSlot = s),
                  child: AnimatedContainer(
                    duration: const Duration(
                        milliseconds: 180),
                    padding:
                    const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.accentAmber
                          .withOpacity(0.15)
                          : card,
                      borderRadius:
                      BorderRadius.circular(10),
                      border: Border.all(
                        color: sel
                            ? AppColors.accentAmber
                            : txtMut
                            .withOpacity(0.2),
                        width: sel ? 1.5 : 1,
                      ),
                    ),
                    child: Text(s,
                        style: TextStyle(
                          color: sel
                              ? AppColors
                              .accentAmber
                              : txtSec,
                          fontSize: 12,
                          fontWeight:
                          FontWeight.w600,
                        )),
                  ),
                );
              }).toList(),
            ),

            // Specialty filter
            const SizedBox(height: 24),
            _label('Specialty', txtSec),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _specs.length,
                itemBuilder: (_, i) {
                  final sel =
                      _specs[i] == _selectedSpec;
                  return GestureDetector(
                    onTap: () => setState(() =>
                    _selectedSpec = _specs[i]),
                    child: AnimatedContainer(
                      duration: const Duration(
                          milliseconds: 180),
                      margin: const EdgeInsets
                          .only(right: 8),
                      padding:
                      const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.accentAmber
                            : surface,
                        borderRadius:
                        BorderRadius.circular(
                            20),
                        border: Border.all(
                          color: sel
                              ? AppColors
                              .accentAmber
                              : txtMut
                              .withOpacity(
                              0.2),
                        ),
                      ),
                      child: Text(_specs[i],
                          style: TextStyle(
                            color: sel
                                ? Colors.black87
                                : txtSec,
                            fontSize: 12,
                            fontWeight:
                            FontWeight.w600,
                          )),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Doctor cards
            if (_filtered.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    widget.userPosition == null
                        ? 'Enable GPS to see '
                        'nearby doctors'
                        : 'No clinics found near '
                        'you',
                    style: TextStyle(
                        color: txtSec,
                        fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._filtered.map(
                      (d) => _doctorCard(context, d)),
          ],
        ),
      ),
    );
  }

  Widget _doctorCard(BuildContext context,
      Map<String, dynamic> d) {
    final bool avail = d['available'] as bool;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;
    final name    = d['name'] as String;
    final initial = name.isNotEmpty ? name[0] : 'D';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: avail
              ? AppColors.accentAmber.withOpacity(0.2)
              : txtMut.withOpacity(0.1),
        ),
      ),
      child: Column(children: [
        Row(children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: surface,
            child: Text(initial,
                style: const TextStyle(
                  color: AppColors.accentAmber,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                )),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '${d['spec']} · ${d['exp']} yrs exp',
                  style: TextStyle(
                      color: txtSec, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.route_rounded,
                      color: AppColors.accentGreen,
                      size: 12),
                  const SizedBox(width: 3),
                  Text(d['distanceStr'],
                      style: const TextStyle(
                        color: AppColors.accentGreen,
                        fontSize: 11,
                      )),
                  const SizedBox(width: 8),
                  const Icon(Icons.star_rounded,
                      color: AppColors.accentAmber,
                      size: 12),
                  const SizedBox(width: 3),
                  Text(
                    (d['rating'] as double)
                        .toStringAsFixed(1),
                    style: TextStyle(
                        color: txtSec, fontSize: 11),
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
              const SizedBox(height: 2),
              Text(
                avail
                    ? 'ETA: ${d['eta']}'
                    : 'Unavailable',
                style: TextStyle(
                  color: avail
                      ? AppColors.accentGreen
                      : txtMut,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: avail
                    ? AppColors.amberGradient
                    : [txtMut, txtMut],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton.icon(
              icon: const Icon(
                  Icons.medical_services_rounded,
                  size: 18),
              label: Text(
                !avail
                    ? 'Not Available'
                    : _selectedSlot.isEmpty
                    ? 'Select a time slot above'
                    : 'Book for $_selectedSlot',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.black87,
                shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(
                    vertical: 12),
              ),
              onPressed: avail &&
                  _selectedSlot.isNotEmpty
                  ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ServiceBookingScreen(
                        args: ServiceBookingArgs(
                          serviceType:
                          'Doctor Home Visit',
                          serviceName: name,
                          serviceDetail:
                          '${d['spec']} · '
                              '₹${d['fee']}',
                          bookingFee: 149,
                          location: d['address'],
                          slotDate:
                          '${_selectedDate.day}/'
                              '${_selectedDate.month}/'
                              '${_selectedDate.year}',
                          slotTime: _selectedSlot,
                        ),
                      ),
                ),
              )
                  : null,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _label(String t, Color color) => Text(t,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ));
}