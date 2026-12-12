import 'package:immoplus_pro/data/models/residence/residence_model.dart';
import 'package:immoplus_pro/features/residence_creation/widgets/common/thousands_formatter.dart';
import 'package:immoplus_pro/utils/utils.dart';

/// Utilitaires de formatage d'une [ResidenceModel] pour le parcours Boost / partage.
abstract final class BoostResidenceFormatter {
  static String formatPropertyType(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1).toLowerCase()}';
  }

  static int bedroomsCount(ResidenceModel residence) {
    var total = 0;
    for (final piece in residence.pieces) {
      if (piece.nom.toLowerCase().contains('chambre')) {
        total += piece.nombre;
      }
    }
    return total;
  }

  static String formatLocation(ResidenceModel residence) {
    // L'API transmet commune et ville comme IDs dans ResidenceModel.
    // L'adresse est le seul libellé de lieu disponible dans ce modèle.
    return residence.adresse.trim();
  }

  static String formatSubtitle(ResidenceModel residence) {
    final type = formatPropertyType(residence.typeResidence);
    final bedrooms = bedroomsCount(residence);
    final location = formatLocation(residence);

    final parts = <String>[
      if (type.isNotEmpty) type,
      if (bedrooms > 0) '$bedrooms chambre(s)',
      if (location.isNotEmpty) location,
    ];
    return parts.join(' · ');
  }

  static String formatNightlyPrice(int price) {
    return '${ThousandsFormatter.format(price, separator: ' ')} FCFA/nuit';
  }

  static String buildDefaultInvitationMessage(ResidenceModel residence) {
    final name = residence.nom.trim();
    final location = formatLocation(residence);
    final buffer = StringBuffer('Bonjour ! Voici ma résidence');
    if (name.isNotEmpty) {
      buffer.write(' $name');
    }

    if (location.isNotEmpty) {
      buffer.write(' à $location');
    }

    final formattedPrice =
        ThousandsFormatter.format(residence.prixReservation, separator: ' ');
    buffer.write(
      ', à $formattedPrice FCFA la nuit. '
      'Cliquez et réservez en quelques clics sur Immo Plus.',
    );

    return buffer.toString();
  }

  static String? resolveImageUrl(ResidenceModel residence) {
    String? rawId;
    if (residence.images.isNotEmpty &&
        residence.images.first.trim().isNotEmpty) {
      rawId = residence.images.first.trim();
    } else if (residence.miniature != null &&
        residence.miniature!.trim().isNotEmpty) {
      rawId = residence.miniature!.trim();
    }

    if (rawId == null || rawId.isEmpty) return null;
    if (rawId.startsWith('http://') || rawId.startsWith('https://')) {
      return rawId;
    }
    return Utils.getImagePath(id: rawId);
  }
}
