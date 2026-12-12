import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/app_router.dart';
import 'package:immoplus_pro/core/injection.dart';
import 'package:immoplus_pro/features/home_v2/pages/pro_status_page.dart';
import 'package:immoplus_pro/services/crashlytics_service.dart';

class _FakeCrashlyticsService extends Fake implements CrashlyticsService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la route du statut pro est enregistrée', () {
    getIt.registerSingleton<CrashlyticsService>(_FakeCrashlyticsService());
    addTearDown(() => getIt.unregister<CrashlyticsService>());

    expect(
      AppRouter.router.namedLocation(ProStatusPage.name),
      ProStatusPage.routePath,
    );
  });
}
