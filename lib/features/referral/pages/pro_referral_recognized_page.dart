import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_models.dart';

/// Écran « Code d'invitation » / « Code reconnu » affiché lors de l'inscription pro (Capture 2 droite).
class ProReferralRecognizedPage extends StatelessWidget {
  const ProReferralRecognizedPage({
    super.key,
    required this.validation,
  });

  final ProReferralValidationResult validation;

  static const Color _kBrandBlue = Color(0xFF213EEB);
  static const Color _kCardBorder = Color(0xFFE6E8EF);
  static const Color _kSoftBlue = Color(0xFFEEF2FF);
  static const Color _kTitleColor = Color(0xFF121826);
  static const Color _kMutedColor = Color(0xFF6B7280);
  static const Color _kSuccessColor = Color(0xFF16A34A);
  static const Color _kSuccessBg = Color(0xFFECFDF5);

  @override
  Widget build(BuildContext context) {
    final referrerName = (validation.referrerName ?? '').trim().isNotEmpty
        ? validation.referrerName!.trim()
        : 'Votre parrain professionnel';
    final code = validation.code ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.of(context).pop(true),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: _kCardBorder),
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: _kTitleColor,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          "Code d'invitation",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _kTitleColor,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 66,
                        height: 66,
                        decoration: const BoxDecoration(
                          color: _kSuccessBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: _kSuccessColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Code reconnu',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _kTitleColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Votre code d'invitation professionnel est valide.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: _kMutedColor,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Carte parrain
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _kCardBorder),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: _kSoftBlue,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    validation.referrerInitials,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: _kBrandBlue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        referrerName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: _kTitleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Vous a invité(e) sur Immo Plus',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: _kMutedColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (code.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _kSoftBlue,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      code,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: _kBrandBlue,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: Color(0xFFF1F3F7)),
                            const SizedBox(height: 10),
                            const Row(
                              children: [
                                Icon(
                                  Iconsax.shield_tick,
                                  size: 16,
                                  color: _kBrandBlue,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Nom affiché avec l'accord de votre parrain.",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _kMutedColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Carte 3 étapes
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _kCardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pour que votre parrain soit récompensé',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _kTitleColor,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _stepRow('1',
                                'Faites valider votre compte professionnel'),
                            const SizedBox(height: 12),
                            _stepRow('2', 'Publiez au moins un bien validé'),
                            const SizedBox(height: 12),
                            _stepRow(
                              '3',
                              'Obtenez une première réservation payée et confirmée',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBrandBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    "Continuer l'inscription",
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepRow(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: _kSoftBlue,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _kBrandBlue,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.35,
                color: Color(0xFF4B5563),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
