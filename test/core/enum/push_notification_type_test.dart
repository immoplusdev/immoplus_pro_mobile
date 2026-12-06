import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/core/enum/push_notification_type.dart';

void main() {
  group('Notification de résidence', () {
    test('un rejet ouvre le formulaire de modification actuel', () {
      expect(
        PushNotificationType.residence.getRoute('res-1', event: 'rejected'),
        '/edit_residence/res-1',
      );
    });

    test('une ancienne notification ouvre la fiche V2', () {
      expect(
        PushNotificationType.residence.getRoute('res-1'),
        '/residence_details_v2/res-1',
      );
    });

    test('sans identifiant, ouvre la liste V2', () {
      expect(PushNotificationType.residence.getRoute(null), '/residences_v2');
    });
  });
}
