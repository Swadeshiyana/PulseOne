import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../ui/theme/pulse_theme.dart';
import '../../../ui/theme/theme_extensions.dart';

class LocationService {
  static Future<Position?> getCurrentPosition() async {
    bool enabled =
    await Geolocator.isLocationServiceEnabled();
    if (!enabled) return null;

    LocationPermission perm =
    await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return null;
    }
    if (perm == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  static Future<String> addressFromPosition(
      Position pos) async {
    try {
      final marks = await placemarkFromCoordinates(
          pos.latitude, pos.longitude);
      final p = marks.first;
      return '${p.street}, ${p.locality}';
    } catch (_) {
      return '${pos.latitude.toStringAsFixed(4)}, '
          '${pos.longitude.toStringAsFixed(4)}';
    }
  }

  static Future<Position?> promptAndRetry(
      BuildContext context) async {
    // Capture theme colors BEFORE the async gap
    final bool isDark =
        Theme.of(context).brightness == Brightness.dark;
    final Color sheetBg = isDark
        ? AppColors.bgCard
        : AppColors.lBgCard;
    final Color handleColor = isDark
        ? AppColors.textMuted
        : AppColors.lTextMuted;
    final Color titleColor = isDark
        ? AppColors.textPrimary
        : AppColors.lTextPrimary;
    final Color subtitleColor = isDark
        ? AppColors.textSecondary
        : AppColors.lTextSecondary;
    final Color outlineColor = isDark
        ? AppColors.textMuted
        : AppColors.lTextMuted;

    await showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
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
                  color: handleColor,
                  borderRadius:
                  BorderRadius.circular(10)),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(18),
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
                  color: titleColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 8),
            Text(
              'Enable GPS so PulseOne can find '
                  'hospitals,\nambulances and doctors '
                  'near you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: subtitleColor,
                  fontSize: 13,
                  height: 1.5),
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
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: subtitleColor,
                  side: BorderSide(
                      color: outlineColor
                          .withOpacity(0.3)),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 13),
                ),
                child: const Text('Not now'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    return getCurrentPosition();
  }
}