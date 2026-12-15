import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/models/dashboard/pro_performance.dart';
import 'package:immoplus_pro/data/repositories/pro_performance_repository.dart';
import 'package:immoplus_pro/features/home_v2/widgets/pro_performance_bento.dart';

Map<String, dynamic> _fixture() {
  final contract = File('docs/CONTRAT-BENTO-PRO.md').readAsStringSync();
  final json =
      RegExp(r'```json\s*([\s\S]*?)```').firstMatch(contract)!.group(1)!;
  return jsonDecode(json) as Map<String, dynamic>;
}

class _FakeRepository extends ProPerformanceRepository {
  final calls = <int>[];

  @override
  Future<ProPerformance> fetch({int days = 30}) async {
    calls.add(days);
    return ProPerformance.fromJson(
      Map<String, dynamic>.from(_fixture()['data'] as Map),
    );
  }
}

void main() {
  test('le dépôt transmet la période et refuse une période inconnue', () async {
    final dio = Dio();
    RequestOptions? request;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      request = options;
      handler.resolve(Response(requestOptions: options, data: _fixture()));
    }));

    final repository = ProPerformanceRepository(dio: dio);
    final data = await repository.fetch(days: 7);
    expect(request!.path, '/pro/dashboard/me');
    expect(request!.queryParameters, {'days': 7});
    expect(data.reliability.points, 82);
    await expectLater(repository.fetch(days: 14), throwsArgumentError);
  });

  testWidgets('objectifs, période des gains et feuille de détail',
      (tester) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProPerformanceBento(
            repository: repository,
            onReliability: () {},
            onCertification: () {},
            onRequests: () {},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Mes objectifs'), findsOneWidget);
    expect(find.text('Gains potentiels'), findsOneWidget);
    expect(find.text('Réservations'), findsOneWidget);
    final cards = find.byType(ColorBento);
    expect(cards, findsNWidgets(4));
    expect(
      tester.getRect(cards.at(3)).width,
      greaterThan(tester.getRect(cards.at(2)).width * 1.8),
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.tap(find.text('7j'));
    await tester.pumpAndSettle();
    expect(repository.calls, [30, 7]);

    await tester.tap(find.text('Gains potentiels'));
    await tester.pumpAndSettle();
    expect(find.text('ESTIMATION DE REVENUS'), findsOneWidget);
    expect(
      find.text(
          'Montant possible si vous acceptez les demandes et gardez votre calendrier à jour.'),
      findsOneWidget,
    );
  });
}
