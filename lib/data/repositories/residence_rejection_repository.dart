import 'package:dio/dio.dart';
import 'package:immoplus_pro/core/network/dio_client.dart';
import 'package:immoplus_pro/data/models/residence/residence_rejection_notice.dart';

class ResidenceRejectionRepository {
  ResidenceRejectionRepository({Dio? dio}) : _dio = dio ?? DioClient().dio;

  final Dio _dio;

  Future<ResidenceRejectionNotice?> pending() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/me/residence-rejections/pending',
    );
    final data = response.data?['data'];
    if (data is! Map) return null;
    return ResidenceRejectionNotice.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> markSeen(String id) async {
    await _dio.post('/me/residence-rejections/$id/seen');
  }

  Future<ResidenceRejectionNotice?> forResidence(String residenceId) async {
    final response =
        await _dio.get<Map<String, dynamic>>('/residences/$residenceId');
    final data = response.data?['data'];
    if (data is! Map) return null;
    final residence = Map<String, dynamic>.from(data);
    final rejection = residence['lastRejection'];
    if (rejection is! Map) return null;
    return ResidenceRejectionNotice.fromJson({
      ...Map<String, dynamic>.from(rejection),
      'residenceId': residenceId,
      'residenceName': residence['nom'],
    });
  }
}
