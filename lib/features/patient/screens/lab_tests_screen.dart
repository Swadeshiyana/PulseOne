import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';
import 'service_booking_screen.dart';
import 'places_service.dart';

class LabTestsScreen extends StatefulWidget {
  final Position? userPosition;
  const LabTestsScreen({super.key, this.userPosition});
  @override
  State<LabTestsScreen> createState() =>
      _LabTestsScreenState();
}

class _LabTestsScreenState extends State<LabTestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final Set<String> _cart  = {};
  List<Map<String, dynamic>> _labs = [];
  bool   _loadingLabs  = true;
  String _selectedLab  = '';

  final Map<String, List<Map<String, dynamic>>>
  _testCategories = {
    'Blood Tests': [
      {'name': 'Complete Blood Count (CBC)',
        'price': 250, 'time': '6 hrs'},
      {'name': 'Blood Glucose (Fasting)',
        'price': 80, 'time': '4 hrs'},
      {'name': 'Lipid Profile',
        'price': 350, 'time': '8 hrs'},
      {'name': 'Thyroid Panel (T3/T4/TSH)',
        'price': 480, 'time': '12 hrs'},
      {'name': 'HbA1c (Diabetes)',
        'price': 320, 'time': '8 hrs'},
      {'name': 'Kidney Function Test',
        'price': 420, 'time': '10 hrs'},
      {'name': 'Liver Function Test',
        'price': 450, 'time': '10 hrs'},
    ],
    'Vitamins': [
      {'name': 'Vitamin D',    'price': 600, 'time': '24 hrs'},
      {'name': 'Vitamin B12',  'price': 450, 'time': '24 hrs'},
      {'name': 'Iron Studies', 'price': 380, 'time': '12 hrs'},
      {'name': 'Calcium Total','price': 180, 'time': '6 hrs'},
    ],
    'Hormones': [
      {'name': 'Testosterone', 'price': 520, 'time': '24 hrs'},
      {'name': 'Estradiol',    'price': 540, 'time': '24 hrs'},
      {'name': 'Cortisol',     'price': 480, 'time': '24 hrs'},
      {'name': 'Insulin',      'price': 560, 'time': '24 hrs'},
    ],
    'Imaging': [
      {'name': 'X-Ray Chest',         'price': 300,  'time': '1 hr'},
      {'name': 'Ultrasound Abdomen',   'price': 800,  'time': '1 hr'},
      {'name': 'ECG (12 Lead)',        'price': 250,  'time': '30 min'},
      {'name': 'ECHO (Heart)',         'price': 1800, 'time': '2 hrs'},
    ],
    'Packages': [
      {'name': 'Basic Health Checkup', 'price': 999,  'time': '24 hrs'},
      {'name': 'Full Body Checkup',    'price': 1999, 'time': '24 hrs'},
      {'name': 'Cardiac Package',      'price': 2499, 'time': '24 hrs'},
      {'name': "Women's Health Panel", 'price': 1499, 'time': '24 hrs'},
    ],
  };

  int get _cartTotal => _cart.fold(0, (sum, name) {
    for (final tests in _testCategories.values) {
      for (final t in tests) {
        if (t['name'] == name) {
          return sum + (t['price'] as int);
        }
      }
    }
    return sum;
  });

  @override
  void initState() {
    super.initState();
    _tab = TabController(
        length: _testCategories.length, vsync: this);
    _fetchLabs();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _fetchLabs() async {
    if (widget.userPosition == null) {
      setState(() => _loadingLabs = false);
      return;
    }
    setState(() => _loadingLabs = true);
    try {
      final results =
      await PlacesService.fetchLabs(
          widget.userPosition!);
      if (mounted) {
        setState(() {
          _labs = results;
          _loadingLabs = false;
          if (_labs.isNotEmpty) {
            _selectedLab = _labs.first['name'];
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingLabs = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg     = context.bgDark;
    final txtPri = context.textPrimary;
    final txtSec = context.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Lab Tests',
            style: TextStyle(color: txtPri)),
        actions: [
          if (_cart.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(
                        Icons.shopping_cart_rounded,
                        color: AppColors.accentPurple),
                    onPressed: _showCart,
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.emergencyRed,
                        shape: BoxShape.circle,
                      ),
                      child: Text('${_cart.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          )),
                    ),
                  ),
                ],
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: AppColors.accentPurple,
          labelColor: AppColors.accentPurple,
          unselectedLabelColor: txtSec,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12),
          tabs: _testCategories.keys
              .map((k) => Tab(text: k))
              .toList(),
        ),
      ),
      body: Column(children: [

        // Nearby labs row
        SizedBox(
          height: 110,
          child: _loadingLabs
              ? const Center(
              child: CircularProgressIndicator(
                  color: AppColors.accentPurple,
                  strokeWidth: 2))
              : _labs.isEmpty
              ? Center(
            child: Text(
              widget.userPosition == null
                  ? 'Enable GPS to see nearby labs'
                  : 'No labs found near you',
              style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 12),
            ),
          )
              : ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
                16, 12, 16, 8),
            itemCount: _labs.length,
            itemBuilder: (_, i) =>
                _labChip(context, _labs[i]),
          ),
        ),

        if (widget.userPosition != null &&
            !_loadingLabs &&
            _labs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                16, 0, 16, 6),
            child: Row(children: [
              const Icon(Icons.location_on_rounded,
                  color: AppColors.accentPurple,
                  size: 13),
              const SizedBox(width: 4),
              Text(
                '${_labs.length} labs near you · '
                    'tap to select',
                style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 11),
              ),
            ]),
          ),

        Expanded(
          child: TabBarView(
            controller: _tab,
            children: _testCategories.entries
                .map((e) =>
                _testList(context, e.value))
                .toList(),
          ),
        ),
      ]),
    );
  }

  Widget _labChip(BuildContext context,
      Map<String, dynamic> lab) {
    final card      = context.bgCard;
    final txtPri    = context.textPrimary;
    final txtMut    = context.textMuted;
    final isSelected = _selectedLab == lab['name'];

    return GestureDetector(
      onTap: () =>
          setState(() => _selectedLab = lab['name']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 190,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentPurple.withOpacity(0.1)
              : card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.accentPurple
                : AppColors.accentPurple
                .withOpacity(0.2),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(lab['name'],
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.accentPurple
                            : txtPri,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen
                        .withOpacity(0.12),
                    borderRadius:
                    BorderRadius.circular(4),
                  ),
                  child: const Text('Home',
                      style: TextStyle(
                        color: AppColors.accentGreen,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      )),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${lab['distanceStr']} · ${lab['address']}',
              style: TextStyle(
                  color: txtMut, fontSize: 9),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.star_rounded,
                  color: AppColors.accentAmber,
                  size: 10),
              const SizedBox(width: 2),
              Text(
                (lab['rating'] as double)
                    .toStringAsFixed(1),
                style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 9),
              ),
              const SizedBox(width: 6),
              Text(
                lab['open'] == true
                    ? 'Open'
                    : 'Closed',
                style: TextStyle(
                  color: lab['open'] == true
                      ? AppColors.accentGreen
                      : context.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _testList(BuildContext context,
      List<Map<String, dynamic>> tests) {
    return ListView.builder(
      padding:
      const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: tests.length,
      itemBuilder: (_, i) =>
          _testCard(context, tests[i]),
    );
  }

  Widget _testCard(BuildContext context,
      Map<String, dynamic> t) {
    final inCart = _cart.contains(t['name']);
    final card   = context.bgCard;
    final txtPri = context.textPrimary;
    final txtMut = context.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: inCart
              ? AppColors.accentPurple.withOpacity(0.4)
              : txtMut.withOpacity(0.15),
          width: inCart ? 1.5 : 1,
        ),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:
            AppColors.accentPurple.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.biotech_rounded,
              color: AppColors.accentPurple, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(t['name'],
                  style: TextStyle(
                    color: txtPri,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 3),
              Row(children: [
                Icon(Icons.access_time_rounded,
                    color: txtMut, size: 11),
                const SizedBox(width: 3),
                Text('Report in ${t['time']}',
                    style: TextStyle(
                        color: txtMut,
                        fontSize: 11)),
              ]),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('₹${t['price']}',
                style: TextStyle(
                  color: txtPri,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                )),
            const SizedBox(height: 5),
            GestureDetector(
              onTap: () => setState(() => inCart
                  ? _cart.remove(t['name'])
                  : _cart.add(t['name'])),
              child: AnimatedContainer(
                duration:
                const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: inCart
                      ? AppColors.accentPurple
                      : AppColors.accentPurple
                      .withOpacity(0.12),
                  borderRadius:
                  BorderRadius.circular(8),
                ),
                child: Text(
                  inCart ? 'Added ✓' : '+ Add',
                  style: TextStyle(
                    color: inCart
                        ? Colors.white
                        : AppColors.accentPurple,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ]),
    );
  }

  void _showCart() {
    final labName = _selectedLab.isNotEmpty
        ? _selectedLab
        : (_labs.isNotEmpty
        ? _labs.first['name']
        : 'Nearest Lab');
    final labAddress = _labs.isNotEmpty
        ? (_labs.firstWhere(
            (l) => l['name'] == labName,
        orElse: () => _labs.first)['address']
    as String)
        : 'Your location';

    showModalBottomSheet(
      context: context,
      backgroundColor: context.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ctx.textMuted,
                  borderRadius:
                  BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Text('Your Test Cart',
                    style: TextStyle(
                      color: ctx.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    )),
                TextButton(
                  onPressed: () {
                    setState(() => _cart.clear());
                    Navigator.pop(context);
                  },
                  child: const Text('Clear all',
                      style: TextStyle(
                          color:
                          AppColors.emergencyRed)),
                ),
              ],
            ),
            if (labName.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(
                    bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accentPurple
                      .withOpacity(0.08),
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Icon(
                      Icons.local_hospital_rounded,
                      color: AppColors.accentPurple,
                      size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Lab: $labName',
                        style: TextStyle(
                          color: ctx.textSecondary,
                          fontSize: 12,
                        )),
                  ),
                ]),
              ),
            ..._cart.map((name) => Padding(
              padding: const EdgeInsets.only(
                  bottom: 8),
              child: Row(children: [
                const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.accentGreen,
                    size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(name,
                      style: TextStyle(
                        color: ctx.textPrimary,
                        fontSize: 13,
                      )),
                ),
              ]),
            )),
            Divider(color: ctx.divider, height: 20),
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: TextStyle(
                        color: ctx.textSecondary,
                        fontSize: 15)),
                Text('₹$_cartTotal',
                    style: TextStyle(
                      color: ctx.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    )),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors:
                      AppColors.emergencyGradient),
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ServiceBookingScreen(
                              args: ServiceBookingArgs(
                                serviceType: 'Lab Tests',
                                serviceName:   labName,
                                serviceDetail:
                                '${_cart.length}'
                                    ' test(s) · Home pickup',
                                bookingFee: 99,
                                location: labAddress,
                              ),
                            ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14),
                  ),
                  child: const Text(
                      'Book Tests & Schedule Pickup',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15)),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}