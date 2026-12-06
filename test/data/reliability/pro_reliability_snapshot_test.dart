import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/models/reliability/pro_reliability_snapshot.dart';

void main() {
  test('préserve le score, le retrait, la solution et les actions', () {
    final snapshot = ProReliabilitySnapshot.fromJson({
      'active': true,
      'enforced': true,
      'points': 72,
      'maxPoints': 100,
      'level': 1,
      'levelLabel': 'À améliorer',
      'manualWarnings': [
        {
          'id': 'w1',
          'status': 'ACTIVE',
          'reason': 'Calendrier incorrect',
          'resolutionAdvice': 'Actualisez les disponibilités',
          'pointsDeduction': 10,
          'pointsBefore': 82,
          'pointsAfter': 72,
          'createdAt': '2026-12-06T10:00:00Z',
        },
      ],
      'sanctions': [],
      'incidents': [
        {
          'id': 'i1',
          'status': 'EXCLUDED',
          'type': 'DEMANDE_EXPIREE',
          'points': 10,
          'contest': {'status': 'ACCEPTED', 'decisionNote': 'Erreur confirmée'},
        },
      ],
      'recovery': {
        'pointsPerCycle': 5,
        'actions': [
          {
            'code': 'NOTIFICATIONS',
            'label': 'Activer les notifications',
            'done': false
          },
        ],
      },
    });

    expect(snapshot.points, 72);
    expect(snapshot.warnings, hasLength(2));
    expect(snapshot.currentWarnings, hasLength(1));
    expect(snapshot.currentWarnings.single.resolutionAdvice,
        'Actualisez les disponibilités');
    expect(snapshot.currentWarnings.single.pointsDeduction, 10);
    expect(snapshot.currentWarnings.single.pointsBefore, 82);
    expect(snapshot.pointsPerCycle, 5);
    expect(snapshot.recoveryActions.single.label, 'Activer les notifications');
    expect(snapshot.warnings.last.contestDecisionNote, 'Erreur confirmée');
  });
}
