import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../strings.dart';

/// Checks location permissions and retrieves the device's current position.
class LocationService {
  /// Requests the current position after checking service and permissions.
  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationServiceException(
        AppStrings.locationServicesDisabled,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationServiceException(
        AppStrings.locationPermissionDenied,
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        AppStrings.locationPermissionDeniedForever,
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const LocationServiceException(AppStrings.locationTimedOut);
    }
  }
}

/// An expected error while requesting the current location.
class LocationServiceException implements Exception {
  /// Creates a location error with a user-facing message.
  const LocationServiceException(this.message);

  /// Message explaining why the location could not be retrieved.
  final String message;
}
