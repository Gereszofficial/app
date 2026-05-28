import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const kDefaultLocation = LatLng(47.4979, 19.0402); // Budapest centrum
const kDefaultLocationName = 'Budapest, Belváros';

class LocationState {
  final LatLng currentLocation;
  final String locationName;

  const LocationState({
    this.currentLocation = kDefaultLocation,
    this.locationName = kDefaultLocationName,
  });
}

class LocationNotifier extends Notifier<LocationState> {
  @override
  LocationState build() => const LocationState();

  void setLocation(LatLng location, String name) {
    state = LocationState(currentLocation: location, locationName: name);
  }
}

final locationProvider = NotifierProvider<LocationNotifier, LocationState>(
  LocationNotifier.new,
);

// Simulates a marker moving from start to end over a given duration.
Stream<LatLng> simulateMovement({
  required LatLng start,
  required LatLng end,
  required Duration duration,
  int steps = 60,
}) async* {
  final stepDuration = Duration(
    milliseconds: duration.inMilliseconds ~/ steps,
  );
  for (int i = 0; i <= steps; i++) {
    final t = i / steps;
    yield LatLng(
      start.latitude + (end.latitude - start.latitude) * t,
      start.longitude + (end.longitude - start.longitude) * t,
    );
    await Future.delayed(stepDuration);
  }
}
