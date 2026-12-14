import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CompetitorMap extends StatefulWidget {
  final List<Map<String, dynamic>> locations;
  final List<Map<String, dynamic>> competitors;
  final List<Map<String, dynamic>> properties;

  final int selectedIndex;
  final ValueChanged<int>? onLocationSelected;

  const CompetitorMap({
    super.key,
    required this.locations,
    required this.competitors,
    required this.properties,
    this.selectedIndex = 0,
    this.onLocationSelected,
  });

  @override
  State<CompetitorMap> createState() => _CompetitorMapState();
}

class _CompetitorMapState extends State<CompetitorMap> {
  final MapController _mapController = MapController();

  static const Distance _distance = Distance(roundResult: false);

  static const double _analysisRadius = 800;

  bool _mapReady = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // Backend koordinatlarını güvenli şekilde okur.
  LatLng? _getPoint(Map<String, dynamic> item) {
    final lat = double.tryParse(item['lat']?.toString() ?? '');

    final lon = double.tryParse(item['lon']?.toString() ?? '');

    if (lat == null || lon == null) return null;

    if (!lat.isFinite || !lon.isFinite) return null;

    if (lat < -90 || lat > 90) return null;
    if (lon < -180 || lon > 180) return null;

    return LatLng(lat, lon);
  }

  Map<String, dynamic>? get _selectedLocation {
    if (widget.locations.isEmpty) return null;

    if (widget.selectedIndex < 0 ||
        widget.selectedIndex >= widget.locations.length) {
      return null;
    }

    return widget.locations[widget.selectedIndex];
  }

  LatLng? get _selectedPoint {
    final location = _selectedLocation;

    if (location == null) return null;

    return _getPoint(location);
  }

  // Bölge değiştiğinde haritayı yeni konuma taşır.
  @override
  void didUpdateWidget(covariant CompetitorMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.locations != widget.locations) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_mapReady) return;

        _centerMap();
      });
    }
  }

  void _centerMap() {
    final center = _selectedPoint;

    if (center == null || !_mapReady) return;

    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: _createCircle(center),
        padding: const EdgeInsets.all(32),
      ),
    );
  }

  // 800 metre yarıçaplı gerçek koordinat çemberi
  List<LatLng> _createCircle(LatLng center) {
    return List.generate(
      121,
      (index) => _distance.offset(center, _analysisRadius, index * 3),
    );
  }

  // Önerilen bölgeler
  List<Marker> _buildLocationMarkers() {
    final markers = <Marker>[];

    for (int i = 0; i < widget.locations.length; i++) {
      final location = widget.locations[i];
      final point = _getPoint(location);

      if (point == null) continue;

      final isSelected = i == widget.selectedIndex;

      markers.add(
        Marker(
          point: point,
          width: 52,
          height: 52,
          child: GestureDetector(
            onTap: () {
              widget.onLocationSelected?.call(i);
            },
            child: Tooltip(
              message: location['name']?.toString() ?? 'Önerilen bölge',
              child: Center(
                child: Container(
                  width: isSelected ? 46 : 36,
                  height: isSelected ? 46 : 36,
                  decoration: BoxDecoration(
                    color: AppColors.recommendedPin,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: isSelected ? 4 : 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x30000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${i + 1}',
                    style: AppTextStyles.cardTitle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  // Seçilen bölgenin 800 metre çevresindeki rakipler
  List<Marker> _buildCompetitorMarkers(LatLng center) {
    final markers = <Marker>[];

    for (final competitor in widget.competitors) {
      final point = _getPoint(competitor);

      if (point == null) continue;

      final distance = _distance(center, point);

      if (distance > _analysisRadius) continue;

      final name = competitor['name']?.toString();

      markers.add(
        Marker(
          point: point,
          width: 20,
          height: 20,
          child: Tooltip(
            message: name == null || name.trim().isEmpty
                ? 'Harita kaydı'
                : name,
            child: Center(
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.competitorPin,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  // Seçilen bölgeyle eşleşen taşınmazlar
  List<Marker> _buildPropertyMarkers() {
    final markers = <Marker>[];

    final selectedLocation = _selectedLocation;

    if (selectedLocation == null || selectedLocation['id'] == null) {
      return markers;
    }

    final selectedId = selectedLocation['id'].toString();

    for (final property in widget.properties) {
      final propertyLocationId = property['locationId']?.toString();

      if (propertyLocationId != selectedId) continue;

      final point = _getPoint(property);

      if (point == null) continue;

      final isApproximate = property['match'] == 'approximate';

      markers.add(
        Marker(
          point: point,
          width: 32,
          height: 32,
          child: Tooltip(
            message: isApproximate
                ? 'Yaklaşık konum'
                : property['address']?.toString() ?? 'Taşınmaz',
            child: Center(
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.propertyPin,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final center = _selectedPoint;

    if (center == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Icon(
              LucideIcons.mapPin,
              size: 32,
              color: AppColors.textSecondary,
            ),

            const SizedBox(height: 12),

            Text(
              'Bu bölge için konum verisi bulunamadı.',
              textAlign: TextAlign.center,
              style: AppTextStyles.helper,
            ),
          ],
        ),
      );
    }

    final circlePoints = _createCircle(center);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Harita başlığı
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(LucideIcons.map, color: AppColors.primary, size: 22),

                const SizedBox(width: 10),

                Expanded(
                  child: Text('Bölge haritası', style: AppTextStyles.cardTitle),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '800 m',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Gerçek harita
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.45,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: center,
                    initialCameraFit: CameraFit.coordinates(
                      coordinates: circlePoints,
                      padding: const EdgeInsets.all(32),
                    ),
                    minZoom: 5,
                    maxZoom: 19,
                    onMapReady: () {
                      _mapReady = true;
                    },
                  ),
                  children: [
                    // OpenStreetMap harita katmanı
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.bolge_analizi',
                      maxNativeZoom: 19,
                    ),

                    // Analiz alanı dolgusu
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: center,
                          radius: _analysisRadius,
                          useRadiusInMeter: true,
                          color: AppColors.selectedArea,
                          borderStrokeWidth: 0,
                        ),
                      ],
                    ),

                    // Kesik çizgili analiz çemberi
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: circlePoints,
                          strokeWidth: 2.5,
                          color: AppColors.analysisCircle,
                          pattern: StrokePattern.dashed(segments: [8.0, 6.0]),
                        ),
                      ],
                    ),

                    // Rakip işletmeler
                    MarkerLayer(markers: _buildCompetitorMarkers(center)),

                    // Taşınmazlar
                    MarkerLayer(markers: _buildPropertyMarkers()),

                    // Önerilen bölgeler
                    MarkerLayer(markers: _buildLocationMarkers()),

                    // Harita kaynak gösterimi
                    const RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution('OpenStreetMap contributors'),
                      ],
                    ),
                  ],
                ),

                // Haritayı merkeze getir butonu
                Positioned(
                  right: 12,
                  top: 12,
                  child: Material(
                    color: AppColors.surface,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    child: IconButton(
                      tooltip: 'Analiz alanına dön',
                      onPressed: _centerMap,
                      icon: const Icon(
                        LucideIcons.locateFixed,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Harita açıklamaları
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _buildLegendItem('Önerilen bölge', AppColors.recommendedPin),

                _buildLegendItem('Rakip işletme', AppColors.competitorPin),

                _buildLegendItem(
                  'Taşınmaz',
                  AppColors.propertyPin,
                  diamond: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Harita renk açıklamaları
  Widget _buildLegendItem(String label, Color color, {bool diamond = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: diamond ? math.pi / 4 : 0,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: diamond ? BoxShape.rectangle : BoxShape.circle,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Flexible(child: Text(label, style: AppTextStyles.helper)),
      ],
    );
  }
}
