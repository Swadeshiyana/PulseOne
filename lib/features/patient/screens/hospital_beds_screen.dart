import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'service_booking_screen.dart';
import 'places_service.dart';

class HospitalBedsScreen extends StatefulWidget {
  final Position? userPosition;
  const HospitalBedsScreen(
      {super.key, this.userPosition});
  @override
  State<HospitalBedsScreen> createState() =>
      _HospitalBedsScreenState();
}

class _HospitalBedsScreenState
    extends State<HospitalBedsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _search  = '';
  bool   _loading = true;
  String _error   = '';
  List<Map<String, dynamic>> _hospitals = [];

  final _bedLabels = [
    'Emergency', 'ICU', 'General', 'Maternity'
  ];
  final _bedTypes = [
    'emergency', 'icu', 'general', 'maternity'
  ];
  final _bedIcons = [
    Icons.emergency_rounded,
    Icons.monitor_heart_rounded,
    Icons.bed_rounded,
    Icons.child_care_rounded,
  ];
  final _bedColors = [
    AppColors.emergencyRed,
    AppColors.medicalBlue,
    AppColors.accentGreen,
    Color(0xFFEC407A),
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _fetchHospitals();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _fetchHospitals() async {
    if (widget.userPosition == null) {
      setState(() {
        _loading = false;
        _error   =
        'Location not available. Enable GPS and retry.';
      });
      return;
    }
    setState(() { _loading = true; _error = ''; });
    try {
      final results = await PlacesService
          .fetchHospitals(widget.userPosition!);
      if (mounted) {
        setState(() {
          _hospitals = results;
          _loading   = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error   =
          'Failed to load hospitals. '
              'Check internet connection.';
        });
      }
    }
  }

  // Generate bed availability using distance as seed
  Map<String, int> _bedData(
      Map<String, dynamic> h, String type) {
    final seed =
    ((h['distance'] as double) * 13).toInt();
    const data = {
      'emergency': [10, 20, 2000],
      'icu':       [5,  15, 5000],
      'general':   [30, 80, 800],
      'maternity': [5,  15, 3000],
    };
    final d = data[type]!;
    return {
      'total':     d[0] + (seed % d[1]),
      'available': seed % (d[0] ~/ 2 + 1),
      'price':     d[2] + (seed * 80),
    };
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.toLowerCase();
    return _hospitals.where((h) =>
    h['name'].toString().toLowerCase().contains(q) ||
        h['address']
            .toString()
            .toLowerCase()
            .contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;
    final txtMut = context.textMuted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Hospital Beds',
            style: TextStyle(color: txtPri)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded,
                color: txtSec),
            onPressed: _fetchHospitals,
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: AppColors.medicalBlue,
          labelColor: AppColors.medicalBlue,
          unselectedLabelColor: txtSec,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 12),
          tabs: List.generate(4, (i) => Tab(
            child: Row(children: [
              Icon(_bedIcons[i],
                  size: 14, color: _bedColors[i]),
              const SizedBox(width: 5),
              Text(_bedLabels[i]),
            ]),
          )),
        ),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            style: TextStyle(color: txtPri),
            decoration: InputDecoration(
              hintText: 'Search hospitals…',
              prefixIcon:
              const Icon(Icons.search_rounded),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                  icon: Icon(Icons.clear_rounded,
                      color: txtMut),
                  onPressed: () =>
                      setState(() => _search = ''))
                  : null,
            ),
            onChanged: (v) =>
                setState(() => _search = v),
          ),
        ),
        Padding(
          padding:
          const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(children: [
            const Icon(Icons.location_on_rounded,
                color: AppColors.emergencyRed, size: 14),
            const SizedBox(width: 4),
            Text(
              _loading
                  ? 'Searching nearby hospitals…'
                  : _error.isNotEmpty
                  ? _error
                  : '${_hospitals.length} hospitals found',
              style: TextStyle(color: txtSec, fontSize: 11),
            ),
          ]),
        ),
        Expanded(
          child: _loading
              ? const Center(
              child: CircularProgressIndicator(
                  color: AppColors.medicalBlue))
              : _error.isNotEmpty
              ? _errorWidget(context)
              : _hospitals.isEmpty
              ? _emptyWidget(context)
              : TabBarView(
            controller: _tab,
            children: List.generate(4,
                    (ti) => _bedList(context,
                    _bedTypes[ti],
                    _bedColors[ti], ti)),
          ),
        ),
      ]),
    );
  }

  Widget _bedList(BuildContext context, String type,
      Color color, int tabIdx) {
    final list = _filtered;
    if (list.isEmpty) {
      return Center(
          child: Text('No hospitals found',
              style: TextStyle(
                  color: context.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: list.length,
      itemBuilder: (_, i) =>
          _card(context, list[i], type, color, tabIdx),
    );
  }

  Widget _card(BuildContext context,
      Map<String, dynamic> h, String type,
      Color color, int tabIdx) {
    final bed      = _bedData(h, type);
    final avail    = bed['available']!;
    final total    = bed['total']!;
    final price    = bed['price']!;
    final hasAvail = avail > 0;
    final ratio    = total > 0 ? avail / total : 0.0;
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtMut = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: color.withOpacity(
                hasAvail ? 0.25 : 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(h['name'],
                          style: TextStyle(
                            color: txtPri,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Row(children: [
                        Icon(Icons.location_on_rounded,
                            color: txtMut, size: 12),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(h['address'],
                              style: TextStyle(
                                  color: txtMut,
                                  fontSize: 11),
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis),
                        ),
                      ]),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.end,
                  children: [
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          color: AppColors.accentAmber,
                          size: 14),
                      const SizedBox(width: 3),
                      Text(
                        (h['rating'] as double)
                            .toStringAsFixed(1),
                        style: TextStyle(
                            color: txtPri,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ]),
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.route_rounded,
                          color: AppColors.accentGreen,
                          size: 12),
                      const SizedBox(width: 3),
                      Text(h['distanceStr'],
                          style: const TextStyle(
                            color: AppColors.accentGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          )),
                    ]),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Text('$avail of $total available',
                    style: TextStyle(
                      color: hasAvail
                          ? AppColors.accentGreen
                          : AppColors.emergencyRed,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    )),
                Text('₹$price / day',
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    )),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: color.withOpacity(0.12),
                valueColor:
                AlwaysStoppedAnimation(color),
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.call_rounded,
                      size: 16),
                  label: const Text('Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                    AppColors.medicalBlue,
                    side: const BorderSide(
                        color: AppColors.medicalBlue),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 10),
                  ),
                  onPressed: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(
                        content:
                        Text('Calling ${h['name']}…'),
                        backgroundColor:
                        AppColors.medicalBlue,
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
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: hasAvail
                          ? AppColors.emergencyGradient
                          : [
                        context.textMuted,
                        context.textMuted
                      ],
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: hasAvail
                        ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ServiceBookingScreen(
                              args: ServiceBookingArgs(
                                serviceType:
                                'Hospital Bed',
                                serviceName:
                                h['name'],
                                serviceDetail:
                                '${_bedLabels[tabIdx]}'
                                    ' Bed · ₹$price/day',
                                bookingFee: 199,
                                location:
                                h['address'],
                              ),
                            ),
                      ),
                    )
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          vertical: 10),
                    ),
                    child: Text(
                      hasAvail
                          ? 'Book Bed'
                          : 'Not Available',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14),
                    ),
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _errorWidget(BuildContext context) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: AppColors.emergencyRed,
                  size: 56),
              const SizedBox(height: 16),
              Text(_error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 14)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchHospitals,
                icon: const Icon(
                    Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                    backgroundColor:
                    AppColors.medicalBlue),
              ),
            ],
          ),
        ),
      );

  Widget _emptyWidget(BuildContext context) =>
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_hospital_outlined,
                size: 56,
                color: context.textMuted
                    .withOpacity(0.4)),
            const SizedBox(height: 16),
            Text('No hospitals found nearby',
                style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );
}