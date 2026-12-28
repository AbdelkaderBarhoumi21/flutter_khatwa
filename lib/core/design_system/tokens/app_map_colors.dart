import 'package:flutter/material.dart';

/// Colors used only when drawing maps (`map/*` in Figma).
///
/// Kept apart from [AppColors] so map code does not grow the main palette
/// (interface segregation). Read them with `context.mapColors`.
@immutable
class AppMapColors extends ThemeExtension<AppMapColors> {
  const AppMapColors({
    required this.land,
    required this.water,
    required this.park,
    required this.building,
    required this.road,
    required this.route,
    required this.zone,
  });

  /// `map/land`: Land.
  final Color land;

  /// `map/water`: Sea, lakes.
  final Color water;

  /// `map/park`: Parks.
  final Color park;

  /// `map/building`: Buildings.
  final Color building;

  /// `map/road`: Roads.
  final Color road;

  /// `map/route`: Run line, route.
  final Color route;

  /// `map/zone`: Geofence circle.
  final Color zone;

  /// Values of the `light/map/*` variables in Figma.
  static const light = AppMapColors(
    land: Color(0xFFECEFEA),
    water: Color(0xFFCBDFE9),
    park: Color(0xFFD3E7D2),
    building: Color(0xFFE1E6DF),
    road: Color(0xFFFFFFFF),
    route: Color(0xFF0B7A43),
    zone: Color(0x240B7A43),
  );

  /// Values of the `dark/map/*` variables in Figma.
  static const dark = AppMapColors(
    land: Color(0xFF1B211E),
    water: Color(0xFF17272F),
    park: Color(0xFF1D3528),
    building: Color(0xFF232A27),
    road: Color(0xFF2F3834),
    route: Color(0xFF4ACB86),
    zone: Color(0x244ACB86),
  );

  @override
  AppMapColors copyWith({
    Color? land,
    Color? water,
    Color? park,
    Color? building,
    Color? road,
    Color? route,
    Color? zone,
  }) {
    return AppMapColors(
      land: land ?? this.land,
      water: water ?? this.water,
      park: park ?? this.park,
      building: building ?? this.building,
      road: road ?? this.road,
      route: route ?? this.route,
      zone: zone ?? this.zone,
    );
  }

  @override
  AppMapColors lerp(covariant ThemeExtension<AppMapColors>? other, double t) {
    if (other is! AppMapColors) return this;
    return AppMapColors(
      land: Color.lerp(land, other.land, t)!,
      water: Color.lerp(water, other.water, t)!,
      park: Color.lerp(park, other.park, t)!,
      building: Color.lerp(building, other.building, t)!,
      road: Color.lerp(road, other.road, t)!,
      route: Color.lerp(route, other.route, t)!,
      zone: Color.lerp(zone, other.zone, t)!,
    );
  }
}
