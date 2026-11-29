import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/models/dashboard/pro_dashboard_badge_model.dart';

void main() {
  group('ProDashboardBadgeModel', () {
    test('parse un badge NEW avec ses couleurs hex et sa version', () {
      final model = ProDashboardBadgeModel.fromJson({
        'serviceKey': 'residences',
        'badge': 'NEW',
        'badgeBackgroundColor': '#1D4ED8',
        'badgeTextColor': '#FFFFFF',
        'version': 3,
      });

      expect(model, isNotNull);
      expect(model!.serviceKey, ProDashboardServiceKey.residences);
      expect(model.badge, ProDashboardBadgeType.newBadge);
      expect(model.hasBadge, isTrue);
      expect(model.version, 3);
      expect(model.resolvedBackgroundColor, const Color(0xFF1D4ED8));
      expect(model.resolvedTextColor, const Color(0xFFFFFFFF));
    });

    test('parse un badge UPDATE avec couleurs par défaut si hex absent', () {
      final model = ProDashboardBadgeModel.fromJson({
        'serviceKey': 'transactions',
        'badge': 'UPDATE',
        'badgeBackgroundColor': null,
        'badgeTextColor': null,
        'version': 2,
      });

      expect(model, isNotNull);
      expect(model!.serviceKey, ProDashboardServiceKey.transactions);
      expect(model.badge, ProDashboardBadgeType.update);
      expect(model.resolvedBackgroundColor, const Color(0xFFB45309));
      expect(model.resolvedTextColor, const Color(0xFFFFFFFF));
    });

    test('ne montre rien quand badge vaut null et ignore une serviceKey inconnue',
        () {
      final noBadge = ProDashboardBadgeModel.fromJson({
        'serviceKey': 'real_estate',
        'badge': null,
        'badgeBackgroundColor': null,
        'badgeTextColor': null,
        'version': 0,
      });
      final unknownService = ProDashboardBadgeModel.fromJson({
        'serviceKey': 'unknown_service',
        'badge': 'NEW',
        'version': 1,
      });

      expect(noBadge, isNotNull);
      expect(noBadge!.serviceKey, ProDashboardServiceKey.realEstate);
      expect(noBadge.hasBadge, isFalse);
      expect(unknownService, isNull);
    });

    test('cleared() retire le badge tout en conservant serviceKey et version',
        () {
      final model = ProDashboardBadgeModel.fromJson({
        'serviceKey': 'boost',
        'badge': 'NEW',
        'badgeBackgroundColor': '#1D4ED8',
        'badgeTextColor': '#FFFFFF',
        'version': 4,
      })!;

      final cleared = model.cleared();
      expect(cleared.serviceKey, ProDashboardServiceKey.boost);
      expect(cleared.hasBadge, isFalse);
      expect(cleared.version, 4);
    });
  });

  group('ProDashboardBadgeSeenResponse', () {
    test('parse acknowledged true et false', () {
      final ack = ProDashboardBadgeSeenResponse.fromJson({
        'data': {
          'serviceKey': 'residences',
          'acknowledged': true,
          'currentVersion': 3,
        },
      });
      final stale = ProDashboardBadgeSeenResponse.fromJson({
        'data': {
          'serviceKey': 'residences',
          'acknowledged': false,
          'currentVersion': 4,
        },
      });

      expect(ack.serviceKey, ProDashboardServiceKey.residences);
      expect(ack.acknowledged, isTrue);
      expect(ack.currentVersion, 3);
      expect(stale.acknowledged, isFalse);
      expect(stale.currentVersion, 4);
    });
  });
}
