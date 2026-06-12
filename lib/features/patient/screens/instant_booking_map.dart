import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'ambulance_booking_screen.dart';
import 'cab_booking_screen.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class InstantBookingMap extends StatefulWidget {
  final Position userLocation;
  const InstantBookingMap(
      {super.key, required this.userLocation});
  @override
  State<InstantBookingMap> createState() =>
      _InstantBookingMapState();
}

class _InstantBookingMapState
    extends State<InstantBookingMap> {
  GoogleMapController? mapController;
  List<dynamic> realHospitals   = [];
  Set<Marker>   hospitalMarkers = {};
  bool   isLoading    = true;
  String errorMessage = '';

  final String placesApiKey =
      'AIzaSyBaf0_tmICjkl8-u7c4akzphbv8OJ47mhM';

  @override
  void initState() {
    super.initState();
    _fetchNearbyHospitals();
  }

  void _onMapCreated(GoogleMapController c) =>
      mapController = c;

  Future<void> _fetchNearbyHospitals() async {
    final lat = widget.userLocation.latitude;
    final lng = widget.userLocation.longitude;

    final url =
        'https://maps.googleapis.com/maps/api/place/'
        'nearbysearch/json?location=$lat,$lng'
        '&radius=8000&type=hospital&keyword=hospital'
        '&key=$placesApiKey';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json['status'] != 'OK' &&
            json['status'] != 'ZERO_RESULTS') {
          setState(() {
            errorMessage =
            'Google API Error: ${json['status']}';
            isLoading = false;
          });
          return;
        }

        final List<dynamic> raw = json['results'];
        final List<dynamic> filtered = [];
        final Set<Marker> markers = {};

        markers.add(Marker(
          markerId: const MarkerId('user'),
          position: LatLng(lat, lng),
          infoWindow:
          const InfoWindow(title: 'You are here'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue),
          zIndex: 2,
        ));

        for (final place in raw) {
          final types =
              (place['types'] as List?)
                  ?.cast<String>() ??
                  [];
          final name =
          place['name'].toString().toLowerCase();

          if (types.contains('pharmacy') ||
              types.contains('dentist') ||
              types.contains('veterinary_care') ||
              name.contains('pharmacy') ||
              name.contains('medical store')) continue;

          final hLat =
          place['geometry']['location']['lat'];
          final hLng =
          place['geometry']['location']['lng'];
          final dist = Geolocator.distanceBetween(
              lat, lng, hLat, hLng);

          place['distance_in_km'] =
              (dist / 1000).toStringAsFixed(1);
          place['distance_raw']        = dist;
          place['pulseone_ambulances'] =
              Random().nextInt(4);

          filtered.add(place);
          markers.add(Marker(
            markerId: MarkerId(place['place_id']),
            position: LatLng(hLat, hLng),
            infoWindow: InfoWindow(
                title: place['name'],
                snippet: place['vicinity']),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed),
          ));
        }

        filtered.sort((a, b) =>
            (a['distance_raw'] as double)
                .compareTo(b['distance_raw'] as double));

        setState(() {
          realHospitals   = filtered;
          hospitalMarkers = markers;
          isLoading       = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage =
        'Network Error: Could not connect '
            'to Google Maps.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg      = context.bgDark;
    final card    = context.bgCard;
    final surface = context.bgSurface;
    final txtPri  = context.textPrimary;
    final txtMut  = context.textMuted;

    final userLatLng = LatLng(
      widget.userLocation.latitude,
      widget.userLocation.longitude,
    );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Nearby Hospitals (10 km)',
            style: TextStyle(color: txtPri)),
        leading: IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: txtPri),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(children: [
        Positioned.fill(
          child: GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
                target: userLatLng, zoom: 12.5),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            markers: hospitalMarkers,
            padding:
            const EdgeInsets.only(bottom: 300),
          ),
        ),

        DraggableScrollableSheet(
          initialChildSize: 0.45,
          minChildSize: 0.1,
          maxChildSize: 0.85,
          builder: (_, scrollCtrl) => Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius:
              const BorderRadius.vertical(
                  top: Radius.circular(24)),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black38,
                    blurRadius: 16)
              ],
            ),
            child: isLoading
                ? const Center(
                child: CircularProgressIndicator(
                    color: AppColors.emergencyRed))
                : errorMessage.isNotEmpty
                ? Center(
              child: Padding(
                padding:
                const EdgeInsets.all(24),
                child: Text(errorMessage,
                    style: const TextStyle(
                      color: AppColors
                          .emergencyRed,
                      fontSize: 15,
                      fontWeight:
                      FontWeight.w700,
                    ),
                    textAlign:
                    TextAlign.center),
              ),
            )
                : realHospitals.isEmpty
                ? Center(
              child: Text(
                'No hospitals found '
                    'within 8 km.',
                style: TextStyle(
                    color: context
                        .textSecondary,
                    fontSize: 15),
              ),
            )
                : Column(children: [
              Container(
                margin: const EdgeInsets
                    .symmetric(
                    vertical: 12),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: txtMut
                      .withOpacity(0.4),
                  borderRadius:
                  BorderRadius
                      .circular(10),
                ),
              ),
              Padding(
                padding:
                const EdgeInsets
                    .symmetric(
                    horizontal: 16),
                child:
                Row(children: [
                  Text(
                    'Nearby Hospitals',
                    style: TextStyle(
                      color: txtPri,
                      fontSize: 16,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                    const EdgeInsets
                        .symmetric(
                        horizontal:
                        10,
                        vertical: 4),
                    decoration:
                    BoxDecoration(
                      color: AppColors
                          .emergencyRed
                          .withOpacity(
                          0.15),
                      borderRadius:
                      BorderRadius
                          .circular(8),
                    ),
                    child: Text(
                      '${realHospitals.length}'
                          ' found',
                      style: const TextStyle(
                        color: AppColors
                            .emergencyRed,
                        fontSize: 12,
                        fontWeight:
                        FontWeight
                            .w700,
                      ),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  padding:
                  const EdgeInsets
                      .symmetric(
                      horizontal: 16),
                  itemCount:
                  realHospitals.length,
                  itemBuilder: (_, i) {
                    final h =
                    realHospitals[i];
                    final int amb =
                    h['pulseone_ambulances'];
                    final bool hasAmb =
                        amb > 0;
                    final String dist =
                    h['distance_in_km'];

                    return Container(
                      margin:
                      const EdgeInsets
                          .only(
                          bottom: 12),
                      padding:
                      const EdgeInsets
                          .all(14),
                      decoration:
                      BoxDecoration(
                        color: surface,
                        borderRadius:
                        BorderRadius
                            .circular(
                            16),
                        border:
                        Border.all(
                          color: hasAmb
                              ? AppColors
                              .emergencyRed
                              .withOpacity(
                              0.25)
                              : AppColors
                              .accentAmber
                              .withOpacity(
                              0.25),
                        ),
                      ),
                      child: Row(children: [
                        Container(
                          padding:
                          const EdgeInsets
                              .all(10),
                          decoration:
                          BoxDecoration(
                            color: hasAmb
                                ? AppColors
                                .emergencyRed
                                .withOpacity(
                                0.12)
                                : AppColors
                                .accentAmber
                                .withOpacity(
                                0.12),
                            shape: BoxShape
                                .circle,
                          ),
                          child: Icon(
                            hasAmb
                                ? Icons
                                .emergency_rounded
                                : Icons
                                .local_taxi_rounded,
                            color: hasAmb
                                ? AppColors
                                .emergencyRed
                                : AppColors
                                .accentAmber,
                            size: 20,
                          ),
                        ),
                        const SizedBox(
                            width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Text(
                                  h['name'],
                                  style: TextStyle(
                                      color:
                                      txtPri,
                                      fontSize:
                                      14,
                                      fontWeight:
                                      FontWeight
                                          .w700),
                                  maxLines:
                                  1,
                                  overflow:
                                  TextOverflow
                                      .ellipsis),
                              const SizedBox(
                                  height: 3),
                              Text(
                                '📍 $dist km'
                                    '  •  🚑 $amb'
                                    ' available',
                                style: TextStyle(
                                    color:
                                    context.textSecondary,
                                    fontSize:
                                    12),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                            width: 10),
                        GestureDetector(
                          onTap: () {
                            if (hasAmb) {
                              Navigator
                                  .push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) =>
                                      AmbulanceBookingScreen(
                                        hospitalName:
                                        h['name'],
                                        distance:
                                        dist,
                                      ),
                                ),
                              );
                            } else {
                              Navigator
                                  .push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) =>
                                      CabBookingScreen(
                                        hospitalName:
                                        h['name'],
                                        distance:
                                        dist,
                                      ),
                                ),
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets
                                .symmetric(
                                horizontal:
                                12,
                                vertical:
                                8),
                            decoration:
                            BoxDecoration(
                              gradient:
                              LinearGradient(
                                colors: hasAmb
                                    ? AppColors
                                    .emergencyGradient
                                    : AppColors
                                    .amberGradient,
                              ),
                              borderRadius:
                              BorderRadius
                                  .circular(
                                  10),
                            ),
                            child: Text(
                              hasAmb
                                  ? 'Book'
                                  : 'Cab',
                              style:
                              TextStyle(
                                color: hasAmb
                                    ? Colors
                                    .white
                                    : Colors
                                    .black87,
                                fontSize:
                                13,
                                fontWeight:
                                FontWeight
                                    .w800,
                              ),
                            ),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}