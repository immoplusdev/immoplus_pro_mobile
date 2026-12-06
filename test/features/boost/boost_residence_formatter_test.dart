import 'package:flutter_test/flutter_test.dart';
import 'package:immoplus_pro/data/models/residence/residence_model.dart';
import 'package:immoplus_pro/features/boost/utils/boost_residence_formatter.dart';

void main() {
  test('le message et le sous-titre affichent l’adresse, pas les IDs de lieu',
      () {
    const residence = ResidenceModel(
      nom: 'Villa Jardin',
      typeResidence: 'villa',
      adresse: 'Cocody Riviera, Abidjan',
      ville: 'a9b81234-1234-4567-8901-abcdef123456',
      commune: 'b9c81234-1234-4567-8901-abcdef123456',
      prixReservation: 50000,
    );

    final message =
        BoostResidenceFormatter.buildDefaultInvitationMessage(residence);
    final subtitle = BoostResidenceFormatter.formatSubtitle(residence);

    expect(
      message,
      'Bonjour ! Voici ma résidence Villa Jardin à Cocody Riviera, Abidjan, '
      'à 50 000 FCFA la nuit. Cliquez et réservez en quelques clics sur Immo Plus.',
    );
    expect(subtitle, contains('Cocody Riviera, Abidjan'));
    expect(message, isNot(contains(residence.ville)));
    expect(message, isNot(contains(residence.commune)));
    expect(subtitle, isNot(contains(residence.ville)));
    expect(subtitle, isNot(contains(residence.commune)));
  });

  test('sans adresse, aucun identifiant de lieu n’est affiché', () {
    const residence = ResidenceModel(
      nom: 'Villa Jardin',
      ville: 'a9b81234-1234-4567-8901-abcdef123456',
      commune: 'b9c81234-1234-4567-8901-abcdef123456',
    );

    final message =
        BoostResidenceFormatter.buildDefaultInvitationMessage(residence);
    expect(BoostResidenceFormatter.formatLocation(residence), isEmpty);
    expect(
      message,
      'Bonjour ! Voici ma résidence Villa Jardin, à 0 FCFA la nuit. '
      'Cliquez et réservez en quelques clics sur Immo Plus.',
    );
    expect(message, isNot(contains(residence.ville)));
    expect(message, isNot(contains(residence.commune)));
  });
}
