import 'package:flutter/material.dart';

/// Clé de service du tableau de bord pro renvoyée par `/me/pro-dashboard-badges`.
enum ProDashboardServiceKey {
  realEstate('real_estate'),
  residences('residences'),
  transactions('transactions'),
  scanner('scanner'),
  statistics('statistics'),
  support('support'),
  boost('boost');

  final String value;
  const ProDashboardServiceKey(this.value);

  static ProDashboardServiceKey? fromValue(String? value) {
    if (value == null) return null;
    for (final key in ProDashboardServiceKey.values) {
      if (key.value == value) return key;
    }
    return null;
  }
}

/// Type de badge affichable sur un service du tableau de bord pro.
enum ProDashboardBadgeType {
  newBadge(
    'NEW',
    defaultBackgroundColor: Color(0xFF1D4ED8),
    defaultTextColor: Color(0xFFFFFFFF),
  ),
  update(
    'UPDATE',
    defaultBackgroundColor: Color(0xFFB45309),
    defaultTextColor: Color(0xFFFFFFFF),
  ),
  rejected(
    'REJETE',
    defaultBackgroundColor: Color(0xFFB42318),
    defaultTextColor: Color(0xFFFFFFFF),
  );

  final String value;
  final Color defaultBackgroundColor;
  final Color defaultTextColor;

  String get label => this == ProDashboardBadgeType.rejected ? 'REJETÉ' : value;

  const ProDashboardBadgeType(
    this.value, {
    required this.defaultBackgroundColor,
    required this.defaultTextColor,
  });

  static ProDashboardBadgeType? fromValue(String? value) {
    if (value == null) return null;
    final normalized = value.trim().toUpperCase();
    for (final type in ProDashboardBadgeType.values) {
      if (type.value == normalized) return type;
    }
    return null;
  }
}

/// Modèle d'un badge associé à un service du tableau de bord pro.
class ProDashboardBadgeModel {
  const ProDashboardBadgeModel({
    required this.serviceKey,
    required this.badge,
    this.badgeBackgroundColor,
    this.badgeTextColor,
    required this.version,
  });

  final ProDashboardServiceKey serviceKey;
  final ProDashboardBadgeType? badge;
  final String? badgeBackgroundColor;
  final String? badgeTextColor;
  final int version;

  bool get hasBadge => badge != null;

  Color get resolvedBackgroundColor =>
      _parseHexColor(badgeBackgroundColor) ??
      badge?.defaultBackgroundColor ??
      const Color(0xFF1D4ED8);

  Color get resolvedTextColor =>
      _parseHexColor(badgeTextColor) ?? badge?.defaultTextColor ?? Colors.white;

  ProDashboardBadgeModel cleared() => ProDashboardBadgeModel(
        serviceKey: serviceKey,
        badge: null,
        badgeBackgroundColor: null,
        badgeTextColor: null,
        version: version,
      );

  static ProDashboardBadgeModel? fromJson(Map<String, dynamic> json) {
    final serviceKey =
        ProDashboardServiceKey.fromValue(json['serviceKey'] as String?);
    if (serviceKey == null) return null;

    return ProDashboardBadgeModel(
      serviceKey: serviceKey,
      badge: ProDashboardBadgeType.fromValue(json['badge'] as String?),
      badgeBackgroundColor: json['badgeBackgroundColor'] as String?,
      badgeTextColor: json['badgeTextColor'] as String?,
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Réponse de `POST /me/pro-dashboard-badges/:serviceKey/seen`.
class ProDashboardBadgeSeenResponse {
  const ProDashboardBadgeSeenResponse({
    required this.serviceKey,
    required this.acknowledged,
    required this.currentVersion,
  });

  final ProDashboardServiceKey? serviceKey;
  final bool acknowledged;
  final int currentVersion;

  factory ProDashboardBadgeSeenResponse.fromJson(Map<String, dynamic> json) {
    final source = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    return ProDashboardBadgeSeenResponse(
      serviceKey:
          ProDashboardServiceKey.fromValue(source['serviceKey'] as String?),
      acknowledged: source['acknowledged'] as bool? ?? false,
      currentVersion: (source['currentVersion'] as num?)?.toInt() ?? 0,
    );
  }
}

Color? _parseHexColor(String? hex) {
  if (hex == null) return null;
  final cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) {
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    return parsed != null ? Color(parsed) : null;
  }
  if (cleaned.length == 8) {
    final parsed = int.tryParse(cleaned, radix: 16);
    return parsed != null ? Color(parsed) : null;
  }
  return null;
}
