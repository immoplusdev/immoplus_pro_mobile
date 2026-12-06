import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/repositories/notification_repository.dart';
import 'package:immoplus_pro/services/analytics_service.dart';
import 'package:immoplus_pro/services/notification_service.dart';
import 'package:immoplus_pro/services/push/push_installation_service.dart';
import 'package:immoplus_pro/services/push/push_message.dart';
import 'package:immoplus_pro/services/push/push_provider.dart';
import 'package:immoplus_pro/utils/session_manager.dart';

class _FakePushProvider implements PushProvider {
  final foreground = StreamController<PushMessage>.broadcast(sync: true);

  @override
  Stream<PushMessage> get onForegroundMessage => foreground.stream;

  @override
  Stream<PushMessage> get onNotificationOpenedApp => const Stream.empty();

  @override
  Future<PushMessage?> getInitialMessage() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeSessionManager implements SessionManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeAnalytics implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _FakePushInstallationService implements PushInstallationService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  test(
      'un push de rejet reçu au premier plan déclenche le signal de mise à jour',
      () async {
    final provider = _FakePushProvider();
    addTearDown(provider.foreground.close);
    final service = NotificationService(
      provider,
      _FakeSessionManager(),
      _FakeNotificationRepository(),
      _FakeAnalytics(),
      _FakePushInstallationService(),
    );
    service.setupNotificationListener();

    provider.foreground.add(const PushMessage(data: {
      'type': 'residence',
      'id': 'residence-1',
      'event': 'rejected',
    }));
    expect(service.residenceRejectionNotifications.value, 1);

    provider.foreground.add(const PushMessage(data: {
      'type': 'residence',
      'id': 'residence-1',
      'event': 'validated',
    }));
    expect(service.residenceRejectionNotifications.value, 1);
  });
}
