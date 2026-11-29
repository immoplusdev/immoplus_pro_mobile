import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:immoplus_pro/core/error/app_error_mapper.dart';
import 'package:immoplus_pro/core/network/dio_client.dart';
import 'package:immoplus_pro/data/models/dashboard/pro_dashboard_badge_model.dart';

/// Repository dédié aux badges (`NEW` / `UPDATE`) des services du tableau de bord pro.
class ProDashboardBadgesRepository {
  ProDashboardBadgesRepository({Dio? dio}) : _dio = dio;

  final Dio? _dio;

  Dio get _client => _dio ?? DioClient().dio;

  static final Options _silentOptions = Options(
    extra: const {AppErrorMapper.silentKey: true},
  );

  /// `GET /me/pro-dashboard-badges` — Récupère les badges actifs par service.
  Future<Map<ProDashboardServiceKey, ProDashboardBadgeModel>>
      getBadges() async {
    try {
      final response = await _client.get<Map<String, dynamic>>(
        '/me/pro-dashboard-badges',
        options: _silentOptions,
      );
      final rawData = response.data?['data'];
      if (rawData is! List) return const {};

      final badges = <ProDashboardServiceKey, ProDashboardBadgeModel>{};
      for (final item in rawData) {
        if (item is Map) {
          final parsed =
              ProDashboardBadgeModel.fromJson(Map<String, dynamic>.from(item));
          if (parsed != null) {
            badges[parsed.serviceKey] = parsed;
          }
        }
      }
      return badges;
    } on DioException catch (e) {
      log('DioError getBadges: ${e.message}', name: 'DASHBOARD_BADGES');
      throw AppErrorMapper.from(e);
    } catch (e) {
      log('Error getBadges: $e', name: 'DASHBOARD_BADGES');
      throw AppErrorMapper.from(e);
    }
  }

  /// `POST /me/pro-dashboard-badges/:serviceKey/seen` — Marque un badge comme vu
  /// pour la [version] affichée.
  Future<ProDashboardBadgeSeenResponse> markBadgeSeen({
    required ProDashboardServiceKey serviceKey,
    required int version,
  }) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '/me/pro-dashboard-badges/${serviceKey.value}/seen',
        data: {'version': version},
        options: _silentOptions,
      );
      return ProDashboardBadgeSeenResponse.fromJson(
        response.data ?? const <String, dynamic>{},
      );
    } on DioException catch (e) {
      log('DioError markBadgeSeen: ${e.message}', name: 'DASHBOARD_BADGES');
      throw AppErrorMapper.from(e);
    } catch (e) {
      log('Error markBadgeSeen: $e', name: 'DASHBOARD_BADGES');
      throw AppErrorMapper.from(e);
    }
  }
}
