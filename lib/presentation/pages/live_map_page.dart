import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/location_service.dart';
import '../../core/theme.dart';

class LiveMapPage extends StatelessWidget {
  const LiveMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    LocationService.shopLocations.forEach((name, c) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: LatLng(c.lat, c.lng),
          child: Tooltip(
            message: name,
            child: Icon(Icons.place, color: AppColors.accent, size: 32),
          ),
        ),
      );
    });
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(0.3163, 32.5856),
        initialZoom: 7,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.attendance_tracker',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }
}
