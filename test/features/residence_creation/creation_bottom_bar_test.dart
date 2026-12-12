import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/features/residence_creation/widgets/layout/creation_bottom_bar.dart';

void main() {
  Future<void> showBar(WidgetTester tester,
      {required bool isFirst,
      required bool isLast,
      bool editing = true}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: const SizedBox(),
        bottomNavigationBar: CreationBottomBar(
          isFirstStep: isFirst,
          isLastStep: isLast,
          isSubmitting: false,
          onPrevious: () {},
          onNext: () {},
          onSave: editing ? () {} : null,
        ),
      ),
    ));
  }

  testWidgets('édition : continuer et enregistrer dès la première étape',
      (tester) async {
    await showBar(tester, isFirst: true, isLast: false);
    expect(find.text('Précédent'), findsNothing);
    expect(find.text('Continuer'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
  });

  testWidgets('édition : les trois actions cohabitent au milieu',
      (tester) async {
    await showBar(tester, isFirst: false, isLast: false);
    expect(find.text('Précédent'), findsOneWidget);
    expect(find.text('Continuer'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
  });

  testWidgets('édition : précédent et enregistrer à la dernière étape',
      (tester) async {
    await showBar(tester, isFirst: false, isLast: true);
    expect(find.text('Précédent'), findsOneWidget);
    expect(find.text('Continuer'), findsNothing);
    expect(find.text('Enregistrer'), findsOneWidget);
  });

  testWidgets('création : la barre habituelle reste disponible',
      (tester) async {
    await showBar(tester, isFirst: true, isLast: false, editing: false);
    expect(find.text('Continuer'), findsOneWidget);
    expect(find.text('Enregistrer'), findsNothing);
  });
}
