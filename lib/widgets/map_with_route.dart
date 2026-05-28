import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/colors.dart';

class MapWithRoute extends StatefulWidget {
  final LatLng userLocation;
  final LatLng? professionalLocation;
  final Stream<LatLng>? movementStream;

  const MapWithRoute({
    super.key,
    required this.userLocation,
    this.professionalLocation,
    this.movementStream,
  });

  @override
  State<MapWithRoute> createState() => _MapWithRouteState();
}

class _MapWithRouteState extends State<MapWithRoute> {
  GoogleMapController? _controller;
  LatLng? _proPosition;

  @override
  void initState() {
    super.initState();
    _proPosition = widget.professionalLocation;
    widget.movementStream?.listen((pos) {
      if (mounted) {
        setState(() => _proPosition = pos);
        _controller?.animateCamera(CameraUpdate.newLatLng(pos));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('user'),
        position: widget.userLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Te'),
      ),
      if (_proPosition != null)
        Marker(
          markerId: const MarkerId('professional'),
          position: _proPosition!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          infoWindow: const InfoWindow(title: 'Szakember'),
        ),
    };

    final midLat = _proPosition != null
        ? (widget.userLocation.latitude + _proPosition!.latitude) / 2
        : widget.userLocation.latitude;
    final midLng = _proPosition != null
        ? (widget.userLocation.longitude + _proPosition!.longitude) / 2
        : widget.userLocation.longitude;

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(midLat, midLng),
        zoom: 14,
      ),
      markers: markers,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      onMapCreated: (c) => _controller = c,
    );
  }
}

// Fallback placeholder for when Google Maps API key is not set
class MapPlaceholder extends StatelessWidget {
  final String label;
  const MapPlaceholder({super.key, this.label = 'Térkép'});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EDF3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map_outlined, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          const Text(
            'Google Maps API key szükséges\na valódi térképhez',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
