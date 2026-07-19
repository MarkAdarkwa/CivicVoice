import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/map_report_entity.dart';
import '../bloc/report_list_cubit.dart';
import '../widgets/map_marker_helpers.dart';
import '../widgets/map_search_bar.dart';
import 'report_detail_screen.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  LatLng? _userLocation;
  bool _locationLoading = true;
  String? _categoryFilter;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _fetchLocation();
    context.read<ReportListCubit>().loadMapReports();
  }

  Future<void> _fetchLocation() async {
    try {
      final position = await sl<LocationService>().getCurrentLocation();
      if (mounted) {
        setState(() {
          _userLocation = LatLng(position.latitude, position.longitude);
          _locationLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _locationLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_locationLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final center = _userLocation ?? const LatLng(0, 0);

    return BlocBuilder<ReportListCubit, ReportListState>(
      builder: (context, state) {
        final filtered = _categoryFilter != null
            ? state.mapReports
                .where((r) => r.category == _categoryFilter)
                .toList()
            : state.mapReports;
        final markers = _buildMarkers(filtered);

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: center,
                initialZoom: _userLocation != null ? 15.0 : 3.0,
                onMapEvent: (event) {
                  if (event is MapEventMoveEnd) {
                    _onMapMoved();
                  }
                },
                onTap: (_, __) => FocusScope.of(context).unfocus(),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.civicvoice.app',
                  maxZoom: 19,
                ),
                MarkerLayer(
                  markers: [
                    if (_userLocation != null)
                      Marker(
                        point: _userLocation!,
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ...markers,
                  ],
                ),
              ],
            ),
            if (state.pendingSyncCount > 0)
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                right: 16,
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_off,
                            size: 16,
                            color: Theme.of(context).colorScheme.onTertiaryContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${state.pendingSyncCount} report(s) pending sync',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onTertiaryContainer,
                                ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.read<ReportListCubit>().syncAndReload(),
                          child: const Text('Sync'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton.small(
                heroTag: 'recenter',
                onPressed: () {
                  if (_userLocation != null) {
                    _mapController.move(_userLocation!, 15.0);
                  }
                },
                child: const Icon(Icons.my_location),
              ),
            ),
            if (state.isMapLoading)
              Positioned(
                top: MediaQuery.of(context).padding.top + 64,
                right: 16,
                child: const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              child: MapSearchBar(
                onCategorySelected: (category) {
                  setState(() => _categoryFilter = category);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _onMapMoved() {
    final bounds = _mapController.camera.visibleBounds;
    context.read<ReportListCubit>().loadMapReports(
          minLng: bounds.west,
          minLat: bounds.south,
          maxLng: bounds.east,
          maxLat: bounds.north,
        );
  }

  List<Marker> _buildMarkers(List<MapReportEntity> reports) {
    // Separate cluster parents/standalone from children
    final clusterChildren = <String, List<MapReportEntity>>{};
    final standalone = <MapReportEntity>[];

    for (final report in reports) {
      final isChild = report.clusterParentId != null &&
          report.clusterParentId != report.id;
      if (isChild) {
        clusterChildren
            .putIfAbsent(report.clusterParentId!, () => [])
            .add(report);
      } else {
        standalone.add(report);
      }
    }

    final markers = <Marker>[];

    for (final report in standalone) {
      final children = clusterChildren[report.id];
      final isCluster = children != null && children.isNotEmpty;
      final color = hexToColor(report.markerColorHex);
      final icon = categoryIcon(report.iconIdentifier);

      markers.add(Marker(
        point: LatLng(report.latitude, report.longitude),
        width: isCluster ? 48 : 36,
        height: isCluster ? 48 : 36,
        child: GestureDetector(
          onTap: () => isCluster
              ? _onClusterTap(report, children)
              : _showReportPreview(report),
          child: isCluster
              ? ClusterMarkerPin(
                  color: color,
                  icon: icon,
                  count: children.length + 1,
                )
              : MapMarkerPin(color: color, icon: icon),
        ),
      ));
    }

    return markers;
  }

  void _onClusterTap(MapReportEntity parent, List<MapReportEntity> children) {
    // Zoom in to separate the clustered markers
    _mapController.move(
      LatLng(parent.latitude, parent.longitude),
      _mapController.camera.zoom + 3,
    );
  }

  void _showReportPreview(MapReportEntity report) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  categoryIcon(report.iconIdentifier),
                  size: 20,
                  color: hexToColor(report.markerColorHex),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    report.mapTooltipTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _StatusChip(status: report.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              report.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _CategoryChip(category: report.category),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(
                      '/report',
                      extra: ReportDetailArgs(
                        title: report.title,
                        description: report.description,
                        category: report.category,
                        latitude: report.latitude,
                        longitude: report.longitude,
                        imageUrl: report.imageUrl,
                        status: report.status,
                        createdAt: report.createdAt,
                      ),
                    );
                  },
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'open' => (Colors.red.shade50, Colors.red.shade700),
      'in_progress' => (Colors.amber.shade50, Colors.amber.shade800),
      'resolved' => (Colors.green.shade50, Colors.green.shade700),
      _ => (Colors.grey.shade100, Colors.grey.shade700),
    };

    final label = switch (status) {
      'open' => 'Open',
      'resolved' => 'Resolved',
      'in_progress' => 'In Progress',
      _ => status[0].toUpperCase() + status.substring(1),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
      ),
    );
  }
}
