import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../shared/widgets/wc_avatar.dart';

class MapMemoriesScreen extends ConsumerStatefulWidget {
  final String tripId;
  const MapMemoriesScreen({super.key, required this.tripId});

  @override
  ConsumerState<MapMemoriesScreen> createState() => _MapMemoriesScreenState();
}

class _MapMemoriesScreenState extends ConsumerState<MapMemoriesScreen> {
  final MapController _mapController = MapController();
  
  _MapPin? _selectedPin;
  bool _isSatellite = false;

  // Mock pins for the map (centered around Bali)
  final List<_MapPin> _mockPins = [
    _MapPin(
      id: 'p1',
      locationName: 'Uluwatu Temple 🌊',
      date: 'Day 1 — Nov 10, 2025',
      latLng: const LatLng(-8.8291, 115.0849),
      imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=400',
      description: 'Stunning cliffside temple and sunset view. We watched the Kecak dance here.',
    ),
    _MapPin(
      id: 'p2',
      locationName: 'Tegalalang Rice Terraces 🌾',
      date: 'Day 2 — Nov 11, 2025',
      latLng: const LatLng(-8.4312, 115.2805),
      imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400',
      description: 'Lush green terraces and the famous Bali swing. Aarav lost his sunglasses!',
    ),
    _MapPin(
      id: 'p3',
      locationName: 'Seminyak Beach 🌴',
      date: 'Day 4 — Nov 13, 2025',
      latLng: const LatLng(-8.6913, 115.1557),
      imageUrl: 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=400',
      description: 'Surfing lessons and dinner at the beachside warung.',
    ),
    _MapPin(
      id: 'p4',
      locationName: 'Mount Batur Volcano 🌋',
      date: 'Day 5 — Nov 14, 2025',
      latLng: const LatLng(-8.2417, 115.3750),
      imageUrl: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=400',
      description: 'Priya and Kabir climbed up at 4 AM to see the sunrise. Absolutely breathtaking.',
    ),
  ];

  void _centerOnAll() {
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: _mockPins.map((p) => p.latLng).toList(),
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  Future<void> _runRouteReplay() async {
    setState(() => _selectedPin = null);
    
    for (final pin in _mockPins) {
      _mapController.move(pin.latLng, 12.0);
      setState(() {
        _selectedPin = pin;
      });
      await Future.delayed(const Duration(milliseconds: 2500));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: AppSizes.iconSm, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Map Memories', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // ── FlutterMap ─────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(-8.5069, 115.2625), // Center of Bali
              initialZoom: 10.0,
            ),
            children: [
              TileLayer(
                urlTemplate: _isSatellite 
                    ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                    : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'wandercrew.travel.app',
              ),
              MarkerLayer(
                markers: _mockPins.map((pin) {
                  final isSel = _selectedPin?.id == pin.id;
                  return Marker(
                    point: pin.latLng,
                    width: isSel ? 65.0 : 50.0,
                    height: isSel ? 65.0 : 50.0,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPin = pin;
                        });
                        _mapController.move(pin.latLng, 12.5);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel ? AppColors.accent : Colors.white,
                            width: isSel ? 3.0 : 2.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.network(
                            pin.imageUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ── Top-Right Map Controls ─────────────────────────
          Positioned(
            top: AppSizes.md,
            right: AppSizes.md,
            child: Column(
              children: [
                _buildMapControl(
                  icon: _isSatellite ? Icons.map_outlined : Icons.public_outlined,
                  onTap: () {
                    setState(() {
                      _isSatellite = !_isSatellite;
                    });
                  },
                  tooltip: 'Satellite View',
                ),
                const SizedBox(height: AppSizes.sm),
                _buildMapControl(
                  icon: Icons.zoom_out_map_rounded,
                  onTap: _centerOnAll,
                  tooltip: 'Center Map',
                ),
                const SizedBox(height: AppSizes.sm),
                _buildMapControl(
                  icon: Icons.play_circle_outline_rounded,
                  onTap: _runRouteReplay,
                  tooltip: 'Route Replay',
                  color: AppColors.accent,
                ),
              ],
            ),
          ),

          // ── Bottom Pin Detail Card ─────────────────────────
          if (_selectedPin != null)
            Positioned(
              left: AppSizes.pagePadding,
              right: AppSizes.pagePadding,
              bottom: MediaQuery.of(context).padding.bottom + AppSizes.md,
              child: Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      child: Image.network(
                        _selectedPin!.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedPin!.locationName,
                                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _selectedPin = null),
                                child: const Icon(Icons.close_rounded, size: 20, color: AppColors.textTertiary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedPin!.date,
                            style: AppTypography.caption.copyWith(color: AppColors.accent, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: AppSizes.xs),
                          Text(
                            _selectedPin!.description,
                            style: AppTypography.bodySm.copyWith(height: 1.35),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().slideY(begin: 0.2, duration: 250.ms).fadeIn(),
            ),
        ],
      ),
    );
  }

  Widget _buildMapControl({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
    Color? color,
  }) {
    return FloatingActionButton.small(
      heroTag: null,
      onPressed: onTap,
      backgroundColor: AppColors.surface,
      foregroundColor: color ?? AppColors.textPrimary,
      elevation: 4,
      child: Icon(icon, size: 20),
    );
  }
}

class _MapPin {
  final String id;
  final String locationName;
  final String date;
  final LatLng latLng;
  final String imageUrl;
  final String description;

  const _MapPin({
    required this.id,
    required this.locationName,
    required this.date,
    required this.latLng,
    required this.imageUrl,
    required this.description,
  });
}
