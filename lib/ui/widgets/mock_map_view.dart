import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/pulse_theme.dart';

class PulseMapView extends StatefulWidget {
  const PulseMapView({
    super.key,
    this.center,
    this.markers = const {},
    this.height = 220,
    this.useGoogleMaps = true,
  });

  final LatLng? center;
  final Set<Marker> markers;
  final double height;
  final bool useGoogleMaps;

  @override
  State<PulseMapView> createState() => _PulseMapViewState();
}

class _PulseMapViewState extends State<PulseMapView> {
  LatLng? _currentPosition;
  bool _isLoading = true;
  GoogleMapController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.center != null) {
      _currentPosition = widget.center;
      _isLoading = false;
    } else {
      _determinePosition();
    }
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _isLoading = false);
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _isLoading = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _isLoading = false);
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
      _controller?.animateCamera(
        CameraUpdate.newLatLng(_currentPosition!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(18);
    
    Widget child;
    if (_isLoading) {
      child = const Center(child: CircularProgressIndicator());
    } else if (_currentPosition == null) {
      child = const Center(child: Text("Unable to fetch location"));
    } else {
      child = GoogleMap(
        initialCameraPosition: CameraPosition(target: _currentPosition!, zoom: 14.3),
        markers: widget.markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        onMapCreated: (controller) => _controller = controller,
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: widget.height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.grey[200],
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: borderRadius,
          ),
          child: child,
        ),
      ),
    );
  }
}
