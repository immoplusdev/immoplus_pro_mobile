import 'package:dio/dio.dart';
import 'package:immoplus_pro/core/error/app_error_mapper.dart';
import 'package:immoplus_pro/core/network/dio_client.dart';
import 'package:immoplus_pro/data/models/dashboard/pro_performance.dart';

class ProPerformanceRepository {
  ProPerformanceRepository({Dio? dio}) : _dio = dio;
  final Dio? _dio;

  Future<ProPerformance> fetch({int days = 30}) async {
    if (days != 7 && days != 30) {
      throw ArgumentError.value(days, 'days', 'Utiliser 7 ou 30 jours');
    }
    final response = await (_dio ?? DioClient().dio).get<Map<String, dynamic>>(
      '/pro/dashboard/me',
      queryParameters: {'days': days},
      options: Options(extra: const {AppErrorMapper.silentKey: true}),
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Performances indisponibles');
    return ProPerformance.fromJson(Map<String, dynamic>.from(data));
  }
}
