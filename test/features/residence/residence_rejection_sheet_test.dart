import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/models/residence/residence_rejection_notice.dart';
import 'package:immoplus_pro/features/residence/widgets/residence_rejection_sheet.dart';

void main() {
  const notice = ResidenceRejectionNotice(
    id: 'rejection-1',
    residenceId: 'residence-1',
    residenceName: 'Villa',
    reasons: ['Photos insuffisantes'],
  );

  testWidgets('le sheet de rejet propose seulement Fermer', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ResidenceRejectionSheet(notice: notice, onClose: () {}),
      ),
    ));

    expect(find.text('Fermer'), findsOneWidget);
    expect(find.text('Voir ma résidence'), findsNothing);
  });
}
