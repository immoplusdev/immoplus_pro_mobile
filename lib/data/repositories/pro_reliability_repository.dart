import 'package:dio/dio.dart';
import 'package:immoplus_pro/core/error/app_error_mapper.dart';
import 'package:immoplus_pro/core/network/dio_client.dart';
import 'package:immoplus_pro/data/models/reliability/pro_reliability_snapshot.dart';
import 'package:immoplus_pro/data/models/reliability/reliability_warning.dart';

class ProReliabilityRepository {
  ProReliabilityRepository({Dio? dio}) : _dio = dio ?? DioClient().dio;

  final Dio _dio;

  Future<ProReliabilitySnapshot> fetchSnapshot() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/pro/reliability/me',
      options: Options(extra: const {AppErrorMapper.silentKey: true}),
    );
    final data = response.data?['data'];
    if (data is! Map) {
      throw const FormatException('Réponse de fiabilité invalide');
    }
    return ProReliabilitySnapshot.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> contestIncident(String id, String message) async {
    await _dio.post<void>(
      '/pro/reliability/incidents/$id/contest',
      data: {'message': message.trim()},
    );
  }

  Future<List<ReliabilityWarning>> currentWarnings() async =>
      (await fetchSnapshot()).currentWarnings;
}
