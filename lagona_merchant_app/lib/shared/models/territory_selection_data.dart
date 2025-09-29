import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/business/business_hub_model.dart';

/// Data model for territory selection with enhanced geocoding
class TerritorySelectionData {
  final String municipality;
  final String province;
  final LatLng coordinates;
  final TerritoryBounds bounds;
  final String bhcode;
  final String hubName;
  final String region;
  final String barangay;
  final String zone;
  final String district;
  final String hierarchicalAddress;

  const TerritorySelectionData({
    required this.municipality,
    required this.province,
    required this.coordinates,
    required this.bounds,
    required this.bhcode,
    this.hubName = '',
    this.region = '',
    this.barangay = '',
    this.zone = '',
    this.district = '',
    this.hierarchicalAddress = '',
  });

  /// Create territory selection from JSON
  factory TerritorySelectionData.fromJson(Map<String, dynamic> json) {
    return TerritorySelectionData(
      municipality: json['municipality'] as String,
      province: json['province'] as String,
      coordinates: LatLng(
        (json['coordinates']['lat'] as num).toDouble(),
        (json['coordinates']['lng'] as num).toDouble(),
      ),
      bounds: TerritoryBounds.fromJson(json['bounds'] as Map<String, dynamic>),
      bhcode: json['bhcode'] as String,
      hubName: json['hub_name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      barangay: json['barangay'] as String? ?? '',
      zone: json['zone'] as String? ?? '',
      district: json['district'] as String? ?? '',
      hierarchicalAddress: json['hierarchical_address'] as String? ?? '',
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'municipality': municipality,
      'province': province,
      'coordinates': {
        'lat': coordinates.latitude,
        'lng': coordinates.longitude,
      },
      'bounds': bounds.toJson(),
      'bhcode': bhcode,
      'hub_name': hubName,
      'region': region,
      'barangay': barangay,
      'zone': zone,
      'district': district,
      'hierarchical_address': hierarchicalAddress,
    };
  }

  /// Copy with updated values
  TerritorySelectionData copyWith({
    String? municipality,
    String? province,
    LatLng? coordinates,
    TerritoryBounds? bounds,
    String? bhcode,
    String? hubName,
    String? region,
    String? barangay,
    String? zone,
    String? district,
    String? hierarchicalAddress,
  }) {
    return TerritorySelectionData(
      municipality: municipality ?? this.municipality,
      province: province ?? this.province,
      coordinates: coordinates ?? this.coordinates,
      bounds: bounds ?? this.bounds,
      bhcode: bhcode ?? this.bhcode,
      hubName: hubName ?? this.hubName,
      region: region ?? this.region,
      barangay: barangay ?? this.barangay,
      zone: zone ?? this.zone,
      district: district ?? this.district,
      hierarchicalAddress: hierarchicalAddress ?? this.hierarchicalAddress,
    );
  }

  /// Get territory center
  LatLng get center => coordinates;

  /// Get camera position for map
  CameraPosition get cameraPosition => CameraPosition(
        target: coordinates,
        zoom: 12.0,
      );

  /// Get boundary circle for map display
  Circle get boundaryCircle => Circle(
        circleId: const CircleId('territory_boundary'),
        center: coordinates,
        radius: bounds.radiusKm * 1000, // Convert km to meters
        fillColor: Colors.blue.withValues(alpha: 0.2),
        strokeColor: Colors.blue,
        strokeWidth: 2,
      );

  /// Get boundary polygon if available
  Polygon? get boundaryPolygon {
    if (bounds.polygonPoints == null || bounds.polygonPoints!.isEmpty) {
      return null;
    }

    final points = bounds.polygonPoints!
        .map((point) => LatLng(point['lat'] as double, point['lng'] as double))
        .toList();

    return Polygon(
      polygonId: const PolygonId('territory_polygon'),
      points: points,
      fillColor: Colors.blue.withValues(alpha: 0.2),
      strokeColor: Colors.blue,
      strokeWidth: 2,
    );
  }

  /// Get display name for territory
  String get displayName {
    if (hierarchicalAddress.isNotEmpty) {
      return hierarchicalAddress;
    }
    return '$municipality, $province';
  }

  /// Get short display name
  String get shortDisplayName => municipality;

  @override
  String toString() {
    return 'TerritorySelectionData(municipality: $municipality, province: $province, bhcode: $bhcode)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TerritorySelectionData &&
          runtimeType == other.runtimeType &&
          municipality == other.municipality &&
          province == other.province &&
          bhcode == other.bhcode;

  @override
  int get hashCode =>
      municipality.hashCode ^ province.hashCode ^ bhcode.hashCode;
}