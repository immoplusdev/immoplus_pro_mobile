import 'package:dio/dio.dart';
import 'package:immoplus_pro/core/error/app_error_mapper.dart';
import 'package:immoplus_pro/core/network/dio_client.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_models.dart';

/// Repository API pour le parrainage professionnel (`/v2/pro/referrals/...`).
class ProReferralRepository {
  ProReferralRepository({Dio? dio}) : _dio = dio ?? DioClient().dio;

  final Dio _dio;
  static const String _base = '/v2/pro/referrals';

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }

  /// Obtenir le code PRO du professionnel connecté (JWT pro requis).
  Future<ProReferralCodeModel> getMyCode() async {
    final res = await _dio.get('$_base/me/code');
    return ProReferralCodeModel.fromJson(_asMap(res.data));
  }

  /// Valider un code d'invitation PRO avant inscription (route publique, sans JWT).
  Future<ProReferralValidationResult> validateCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return ProReferralValidationResult.invalid(reason: 'EMPTY_CODE');
    }

    try {
      final res = await _dio.post(
        '$_base/validate',
        data: {'code': normalized},
        options: Options(extra: const {AppErrorMapper.silentKey: true}),
      );
      return ProReferralValidationResult.fromJson(_asMap(res.data));
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 400 || statusCode == 404 || statusCode == 422) {
        final map = _asMap(e.response?.data);
        if (map.isNotEmpty) {
          final parsed = ProReferralValidationResult.fromJson(map);
          if (!parsed.valid) return parsed;
        }
        return ProReferralValidationResult.invalid(
          code: normalized,
          reason: map['reason']?.toString() ??
              map['message']?.toString() ??
              'CODE_INVALID',
        );
      }
      rethrow;
    }
  }

  /// Consulter son propre statut de qualification en tant que filleul (JWT pro requis).
  Future<ProReferralSelfStatus> getMyStatus() async {
    final res = await _dio.get(
      '$_base/me/status',
      options: Options(extra: const {AppErrorMapper.silentKey: true}),
    );
    return ProReferralSelfStatus.fromJson(_asMap(res.data));
  }

  /// Lister les professionnels invités par le parrain connecté (JWT pro requis).
  Future<ProReferralsPageModel> getMyReferrals({
    int page = 1,
    int limit = 50,
  }) async {
    final res = await _dio.get(
      '$_base/me/referrals',
      queryParameters: {
        'page': page,
        'limit': limit,
      },
      options: Options(extra: const {AppErrorMapper.silentKey: true}),
    );
    return ProReferralsPageModel.fromJson(_asMap(res.data));
  }

  /// Lister les récompenses acquises par le parrain pro (JWT pro requis).
  Future<ProReferralRewardsModel> getMyRewards({
    int page = 1,
    int limit = 50,
  }) async {
    final res = await _dio.get(
      '$_base/me/rewards',
      queryParameters: {
        'page': page,
        'limit': limit,
      },
      options: Options(extra: const {AppErrorMapper.silentKey: true}),
    );
    return ProReferralRewardsModel.fromJson(_asMap(res.data));
  }
}
