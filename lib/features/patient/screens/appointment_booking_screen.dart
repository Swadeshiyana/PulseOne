import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'service_booking_screen.dart';
import 'places_service.dart';

class AppointmentBookingScreen extends StatefulWidget {
  final Position? userPosition;
  const AppointmentBookingScreen(
      {super.key, this.userPosition});
  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState
    extends State<AppointmentBookingScreen> {
  String   _selectedSpec = 'All';
  String   _selectedSlot = '';
  DateTime _selectedDate = DateTime.now();
  bool     _loading      = true;
  List<Map<String, dynamic>> _places = [];

  static const Color _accent = Color(0xFF26C6DA);

  final List<String> _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  final List<String> _specs = [
    'All', 'General', 'Cardiology', 'Orthopedics',
    'Neurology', 'ENT', 'Ophthalmology', 'Psychiatry',
  ];
  final List<String> _slots = [
    '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM',
    '2:00 PM',  '3:00 PM',  '4:00 PM',  '5:00 PM',
  ];

  static const _specList = [
    'General', 'Cardiology', 'Orthopedics',
    'Neurology', 'ENT', 'Ophthalmology', 'Psychiatry',
  ];
  static const _feeBase = [
    400, 1000, 1200, 1500, 800, 900, 1100
  ];
  static const _availList = [
    'Today', 'Today', 'Tomorrow',
    'Today', 'Today', 'Tomorrow', 'Today'
  ];

  @override
  void initState() {
    super.initState();
    _fetchPlaces();
  }

  Future<void> _fetchPlaces() async {
    if (widget.userPosition == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      // Fetch both hospitals and clinics
      final hospitals = await PlacesService
          .fetchHospitals(widget.userPosition!);
      final clinics = await PlacesService
          .fetchClinics(widget.userPosition!);

      // Merge and deduplicate by name
      final all = [...hospitals, ...clinics];
      final seen = <String>{};
      final unique = all.where((p) {
        if (seen.contains(p['name'])) return false;
        seen.add(p['name']);
        return true;
      }).toList();

      // Sort by distance
      unique.sort((a, b) =>
          (a['distance'] as double)
              .compareTo(b['distance'] as double));

      // Enrich with specialty/fee/availability
      final enriched = unique
          .asMap()
          .entries
          .map((e) {
        final idx = e.key % _specList.length;
        final seed =
        ((e.value['distance'] as double) * 11)
            .toInt();
        return {
          ...e.value,
          'spec':      _specList[idx],
          'fee':       _feeBase[idx] + (seed * 30),
          'nextAvail': _availList[idx],
          'consults':  500 + (seed * 50),
          'phone':     '',
        };
      })
          .toList();

      if (mounted) {
        setState(() {
          _places = enriched;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered =>
      _selectedSpec == 'All'
          ? _places
          : _places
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
        title: Text('Book Appointment',
            style: TextStyle(color: txtPri)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded,
                color: txtSec),
            onPressed: _fetchPlaces,
          ),
        ],
      ),
      body: _loading
          ? const Center(
          child: CircularProgressIndicator(
              color: Color(0xFF26C6DA)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            // Location banner
            if (widget.userPosition != null)
              Container(
                margin: const EdgeInsets.only(
                    bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.08),
                  borderRadius:
                  BorderRadius.circular(12),
                  border: Border.all(
                      color:
                      _accent.withOpacity(0.2)),
                ),
                child: Row(children: [
                  const Icon(
                      Icons.location_on_rounded,
                      color: _accent,
                      size: 14),
                  const SizedBox(width: 8),
                  Text(
                    '${_places.length} hospitals'
                        ' & clinics near you',
                    style: TextStyle(
                        color: txtSec,
                        fontSize: 12),
                  ),
                ]),
              ),

            // Date picker
            _label('Choose Date', txtSec),
            const SizedBox(height: 10),
            SizedBox(
              height: 72,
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
                      width: 58,
                      margin: const EdgeInsets
                          .only(right: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? _accent
                            .withOpacity(0.15)
                            : card,
                        borderRadius:
                        BorderRadius.circular(
                            14),
                        border: Border.all(
                          color: sel
                              ? _accent
                              : txtMut
                              .withOpacity(0.2),
                          width: sel ? 1.5 : 1,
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
                                  ? _accent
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
                                    ? _accent
                                    : txtPri,
                                fontSize: 20,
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
            _label('Choose Time', txtSec),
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
                        vertical: 9),
                    decoration: BoxDecoration(
                      color: sel
                          ? _accent
                          .withOpacity(0.12)
                          : card,
                      borderRadius:
                      BorderRadius.circular(10),
                      border: Border.all(
                        color: sel
                            ? _accent
                            : txtMut
                            .withOpacity(0.2),
                        width: sel ? 1.5 : 1,
                      ),
                    ),
                    child: Text(s,
                        style: TextStyle(
                          color: sel
                              ? _accent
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
            _label('Choose Specialty', txtSec),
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
                            ? _accent
                            : surface,
                        borderRadius:
                        BorderRadius.circular(
                            20),
                        border: Border.all(
                          color: sel
                              ? _accent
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

            // Results
            if (_filtered.isEmpty)
              Center(
                child: Padding(
                  padding:
                  const EdgeInsets.all(32),
                  child: Text(
                    widget.userPosition == null
                        ? 'Enable GPS to see '
                        'nearby hospitals'
                        : 'No results found '
                        'for this specialty',
                    style: TextStyle(
                        color: txtSec,
                        fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._filtered.map((d) =>
                  _appointmentCard(context, d)),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard(BuildContext context,
      Map<String, dynamic> d) {
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtSec  = context.textSecondary;
    final txtMut  = context.textMuted;
    final name    = d['name'] as String;
    final initial = name.isNotEmpty ? name[0] : 'H';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: _accent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: surface,
              child: Text(initial,
                  style: const TextStyle(
                    color: _accent,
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
                    d['spec'],
                    style: TextStyle(
                        color: txtSec, fontSize: 12),
                  ),
                  const SizedBox(height: 3),
                  Row(children: [
                    Icon(Icons.location_on_rounded,
                        color: txtMut, size: 11),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        '${d['address']} · '
                            '${d['distanceStr']}',
                        style: TextStyle(
                            color: txtMut,
                            fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    )),
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.accentAmber,
                      size: 12),
                  const SizedBox(width: 2),
                  Text(
                    (d['rating'] as double)
                        .toStringAsFixed(1),
                    style: TextStyle(
                        color: txtSec, fontSize: 11),
                  ),
                ]),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen
                        .withOpacity(0.12),
                    borderRadius:
                    BorderRadius.circular(6),
                  ),
                  child: Text(d['nextAvail'],
                      style: const TextStyle(
                        color: AppColors.accentGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      )),
                ),
              ],
            ),
          ]),

          const SizedBox(height: 14),

          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.directions_rounded,
                    size: 15),
                label: const Text('Directions'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accent,
                  side: const BorderSide(color: _accent),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 10),
                ),
                onPressed: () =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(
                      content: Text(
                          'Opening directions to $name…'),
                      backgroundColor: _accent,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                    )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.12),
                  borderRadius:
                  BorderRadius.circular(10),
                  border: Border.all(
                      color:
                      _accent.withOpacity(0.4)),
                ),
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ServiceBookingScreen(
                            args: ServiceBookingArgs(
                              serviceType: 'Appointment',
                              serviceName: name,
                              serviceDetail:
                              '${d['spec']}',
                              bookingFee: 99,
                              location: d['address'],
                              slotDate:
                              '${_selectedDate.day}/'
                                  '${_selectedDate.month}/'
                                  '${_selectedDate.year}',
                              slotTime:
                              _selectedSlot.isEmpty
                                  ? 'Walk-in'
                                  : _selectedSlot,
                            ),
                          ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: _accent,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 10),
                  ),
                  child: const Text('Book Now',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      )),
                ),
              ),
            ),
          ]),
        ],
      ),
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