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
  final int radiusM;
  final bool isFamily;
  final bool competitorsTruncated;
  final ValueChanged<int>? onLocationSelected;

  const CompetitorMap({
    super.key,
    required this.locations,
    required this.competitors,
    required this.properties,
    this.selectedIndex = 0,
    this.radiusM = 800,
    this.isFamily = false,
    this.competitorsTruncated = false,
    this.onLocationSelected,
  });

  @override
  State<CompetitorMap> createState() => _CompetitorMapState();
}

class _CompetitorMapState extends State<CompetitorMap> {
  final MapController _mapController = MapController();

  static const Distance _distance = Distance(roundResult: false);

  bool _mapReady = false;
  bool _tileError = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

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

  // Backend tarafından uygulanan analiz yarıçapı
  double get _analysisRadius {
    final radius = double.tryParse(
      _selectedLocation?['radiusM']?.toString() ?? '',
    );

    if (radius != null && [400.0, 800.0, 1500.0].contains(radius)) {
      return radius;
    }

    if ([400, 800, 1500].contains(widget.radiusM)) {
      return widget.radiusM.toDouble();
    }

    return 800;
  }

  String get _radiusLabel {
    if (_analysisRadius == 1500) {
      return '1,5 km';
    }

    return '${_analysisRadius.toInt()} m';
  }

  @override
  void didUpdateWidget(covariant CompetitorMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldIndex = oldWidget.selectedIndex;

    final oldLocation = oldIndex >= 0 && oldIndex < oldWidget.locations.length
        ? oldWidget.locations[oldIndex]
        : null;

    final currentLocation = _selectedLocation;

    final changed =
        oldIndex != widget.selectedIndex ||
        oldWidget.radiusM != widget.radiusM ||
        oldLocation?['id'] != currentLocation?['id'] ||
        oldLocation?['radiusM'] != currentLocation?['radiusM'] ||
        oldLocation?['lat'] != currentLocation?['lat'] ||
        oldLocation?['lon'] != currentLocation?['lon'];

    if (changed) {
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

  // Dinamik analiz çemberi
  List<LatLng> _createCircle(LatLng center) {
    return List.generate(
      121,
      (index) => _distance.offset(center, _analysisRadius, index * 3),
    );
  }

  // Önerilen araştırma bölgeleri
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
                  alignment: Alignment.center,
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

  // v4.1 rakip eşleştirmesi
  List<Marker> _buildCompetitorMarkers(LatLng center) {
    if (widget.isFamily) return [];

    final markers = <Marker>[];

    final selectedId = _selectedLocation?['id']?.toString();

    if (selectedId == null) return markers;

    for (final competitor in widget.competitors) {
      final point = _getPoint(competitor);

      if (point == null) continue;

      final locationIds = competitor['locationIds'];

      if (locationIds is List) {
        final belongsToLocation = locationIds.any(
          (id) => id.toString() == selectedId,
        );

        if (!belongsToLocation) continue;
      } else {
        // Önceki API sürümüyle uyumluluk
        final distance = _distance(center, point);

        if (distance > _analysisRadius) continue;
      }

      markers.add(
        Marker(
          point: point,
          width: 20,
          height: 20,
          child: Tooltip(
            message: 'Harita kaydı',
            child: Center(
              child: Container(
                width: 13,
                height: 13,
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

  // v4.1 taşınmaz eşleştirmesi
  List<Marker> _buildPropertyMarkers() {
    final markers = <Marker>[];

    final location = _selectedLocation;

    if (location == null) return markers;

    final selectedId = location['id']?.toString();

    final propertyIds = location['propertyIds'];

    for (final property in widget.properties) {
      final propertyId = property['id']?.toString();

      if (propertyIds is List) {
        if (propertyId == null) continue;

        final belongsToLocation = propertyIds.any(
          (id) => id.toString() == propertyId,
        );

        if (!belongsToLocation) continue;
      } else {
        if (selectedId == null ||
            property['locationId']?.toString() != selectedId) {
          continue;
        }
      }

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

  void _handleTileError() {
    if (_tileError || !mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tileError) {
        setState(() {
          _tileError = true;
        });
      }
    });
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
                  child: Text(
                    widget.isFamily ? 'Yaşam alanları' : 'Bölge haritası',
                    style: AppTextStyles.cardTitle,
                  ),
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
                    _radiusLabel,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // İnteraktif harita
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
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.bolge_analizi',
                      maxNativeZoom: 19,
                      errorTileCallback: (tile, error, stack) {
                        _handleTileError();
                      },
                    ),

                    // Seçili analiz alanı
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

                    // Dinamik kesik çember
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
                    if (!widget.isFamily)
                      MarkerLayer(markers: _buildCompetitorMarkers(center)),

                    // Taşınmazlar
                    MarkerLayer(markers: _buildPropertyMarkers()),

                    // Önerilen bölgeler
                    MarkerLayer(markers: _buildLocationMarkers()),

                    const RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution('OpenStreetMap contributors'),
                      ],
                    ),
                  ],
                ),

                // Merkeze dön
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

          // Harita yükleme uyarısı
          if (_tileError)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Haritanın bazı bölümleri yüklenemedi. '
                'Analiz sonuçlarını aşağıdan inceleyebilirsiniz.',
                style: AppTextStyles.helper.copyWith(color: AppColors.warning),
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

                if (!widget.isFamily)
                  _buildLegendItem('Rakip işletme', AppColors.competitorPin),

                _buildLegendItem(
                  widget.isFamily ? 'Konut' : 'Taşınmaz',
                  AppColors.propertyPin,
                  diamond: true,
                ),
              ],
            ),
          ),

          // Eksik rakip verisi uyarısı
          if (widget.competitorsTruncated && !widget.isFamily)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Yoğunluk nedeniyle tüm rakip noktaları '
                'haritada gösterilmemektedir.',
                style: AppTextStyles.helper.copyWith(color: AppColors.warning),
              ),
            ),

          const Divider(height: 1),

          // Veri kaynağı ve tarih
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  LucideIcons.info,
                  size: 17,
                  color: AppColors.textSecondary,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    '© OpenStreetMap katkıcıları\n'
                    'Analiz veri tarihi: 09.12.2026\n'
                    'Mesafeler kuş uçuşudur.',
                    style: AppTextStyles.helper,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
