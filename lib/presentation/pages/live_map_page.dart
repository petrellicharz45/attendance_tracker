import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/location_service.dart';
import '../../core/theme.dart';
import '../../data/presence_repository_impl.dart';
import '../../domain/entities/presence_record.dart';
import '../widgets/card.dart';

class LiveMapPage extends StatelessWidget {
  const LiveMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final presence = PresenceRepositoryImpl();

    return StreamBuilder<List<PresenceRecord>>(
      stream: presence.watchPresence(),
      builder: (context, snapshot) {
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

        final liveAgents = snapshot.data ?? const [];
        for (final item in liveAgents) {
          markers.add(
            Marker(
              width: 110,
              height: 56,
              point: LatLng(item.lat, item.lng),
              child: Tooltip(
                message: '${item.agentName} · ${item.shop} · ${item.status}',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.person_pin_circle,
                      color: AppColors.green,
                      size: 34,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        item.agentName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Stack(
          children: [
            FlutterMap(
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
            ),
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.map_outlined,
                      color: AppColors.accent,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Live map · ${liveAgents.length} active agents',
                        style: TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${LocationService.shopLocations.length} shops',
                      style: TextStyle(color: AppColors.textSub, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
