import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/models/app_usage/app_session_models.dart';
import 'package:immoplus_pro/data/repositories/app_usage_repository.dart';
import 'package:immoplus_pro/services/app_usage_tracker_service.dart';

class _FakeAppUsageRepository extends AppUsageRepository {
  final List<({String sessionId, AppUsageApp app})> started = [];
  final List<String> heartbeats = [];
  final List<String> ended = [];

  AppSessionState nextHeartbeatState = AppSessionState.active;

  @override
  Future<AppSessionModel> startSession({
    required String sessionId,
    required AppUsageApp app,
  }) async {
    started.add((sessionId: sessionId, app: app));
    return AppSessionModel(
      sessionId: sessionId,
      app: app,
      activeSeconds: 0,
      state: AppSessionState.active,
    );
  }

  @override
  Future<AppSessionModel> heartbeat({required String sessionId}) async {
    heartbeats.add(sessionId);
    final state = nextHeartbeatState;
    nextHeartbeatState = AppSessionState.active;
    return AppSessionModel(
      sessionId: sessionId,
      app: AppUsageApp.pro,
      activeSeconds: 60,
      state: state,
    );
  }

  @override
  Future<AppSessionModel> endSession({required String sessionId}) async {
    ended.add(sessionId);
    return AppSessionModel(
      sessionId: sessionId,
      app: AppUsageApp.pro,
      activeSeconds: 60,
      state: AppSessionState.ended,
    );
  }
}

void main() {
  group('AppSessionModel & AppUsageModel', () {
    test('parse la réponse de session dans data avec enums typés', () {
      final model = AppSessionModel.fromJson({
        'data': {
          'sessionId': '550e8400-e29b-41d4-a716-446655440000',
          'app': 'pro',
          'startedAt': '2026-11-27T14:00:00.000Z',
          'lastActivityAt': '2026-11-27T14:01:00.000Z',
          'endedAt': null,
          'activeSeconds': 60,
          'state': 'ACTIVE',
        },
      });

      expect(model.sessionId, '550e8400-e29b-41d4-a716-446655440000');
      expect(model.app, AppUsageApp.pro);
      expect(model.activeSeconds, 60);
      expect(model.state, AppSessionState.active);
      expect(model.isEnded, isFalse);
      expect(model.endedAt, isNull);
    });

    test('parse la réponse GET /me/app-usage', () {
      final usage = AppUsageModel.fromJson({
        'data': {
          'from': '2026-11-01',
          'to': '2026-11-27',
          'totalActiveSeconds': 5400,
          'sessionsStarted': 3,
          'days': [
            {
              'app': 'client',
              'day': '2026-11-27',
              'activeSeconds': 5400,
            },
          ],
        },
      });

      expect(usage.from, '2026-11-01');
      expect(usage.to, '2026-11-27');
      expect(usage.totalActiveSeconds, 5400);
      expect(usage.sessionsStarted, 3);
      expect(usage.days, hasLength(1));
      expect(usage.days.first.app, AppUsageApp.client);
      expect(usage.days.first.day, '2026-11-27');
      expect(usage.days.first.activeSeconds, 5400);
    });
  });

  group('AppUsageTrackerService', () {
    test('ne fait aucun appel si non authentifié', () async {
      final repo = _FakeAppUsageRepository();
      final service = AppUsageTrackerService.testable(
        repository: repo,
        isAuthenticated: () async => false,
        uuidGenerator: () => 'uuid-1',
      );
      addTearDown(service.dispose);

      await service.onForeground();

      expect(repo.started, isEmpty);
      expect(service.currentSessionId, isNull);
      expect(service.hasActiveHeartbeat, isFalse);
    });

    test('démarre au premier plan, redémarre si ENDED au heartbeat, et termine en arrière-plan', () async {
      final repo = _FakeAppUsageRepository();
      var counter = 0;
      final service = AppUsageTrackerService.testable(
        repository: repo,
        isAuthenticated: () async => true,
        uuidGenerator: () => 'uuid-${++counter}',
      );
      addTearDown(service.dispose);

      await service.onForeground();
      expect(repo.started.length, 1);
      expect(repo.started.first.sessionId, 'uuid-1');
      expect(repo.started.first.app, AppUsageApp.pro);
      expect(service.hasActiveHeartbeat, isTrue);

      // Heartbeat actif : garde la même session
      await service.sendHeartbeat();
      expect(repo.heartbeats, ['uuid-1']);
      expect(service.currentSessionId, 'uuid-1');

      // Heartbeat renvoie ENDED -> nouvelle session avec nouvel UUID
      repo.nextHeartbeatState = AppSessionState.ended;
      await service.sendHeartbeat();
      expect(repo.started.length, 2);
      expect(repo.started.last.sessionId, 'uuid-2');
      expect(service.currentSessionId, 'uuid-2');

      // Passage en arrière-plan -> arrête le heartbeat et appelle end
      await service.onBackground();
      expect(service.hasActiveHeartbeat, isFalse);
      expect(service.currentSessionId, isNull);
      expect(repo.ended, ['uuid-2']);
    });

    test('termine la session à la déconnexion', () async {
      final repo = _FakeAppUsageRepository();
      final service = AppUsageTrackerService.testable(
        repository: repo,
        isAuthenticated: () async => true,
        uuidGenerator: () => 'uuid-logout',
      );
      addTearDown(service.dispose);

      await service.onUserAuthenticated();
      expect(service.currentSessionId, 'uuid-logout');

      await service.onUserLogout();
      expect(repo.ended, ['uuid-logout']);
      expect(service.currentSessionId, isNull);
      expect(service.hasActiveHeartbeat, isFalse);
    });
  });
}
