import 'package:flutter/material.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_models.dart';
import 'package:intl/intl.dart';

enum _StepVisualState { done, active, locked, failed }

/// Écran « Suivi de qualification » (Capture 3 : 4 états timeline).
class ProReferralQualificationPage extends StatelessWidget {
  const ProReferralQualificationPage({
    super.key,
    required this.referral,
    this.isSelfView = false,
  });

  final ProReferralItem referral;
  final bool isSelfView;

  static const Color _kBrandBlue = Color(0xFF213EEB);
  static const Color _kCardBorder = Color(0xFFE6E8EF);
  static const Color _kSoftBlue = Color(0xFFEEF2FF);
  static const Color _kTitleColor = Color(0xFF121826);
  static const Color _kMutedColor = Color(0xFF6B7280);
  static const Color _kSuccessColor = Color(0xFF16A34A);
  static const Color _kSuccessBg = Color(0xFFECFDF5);
  static const Color _kErrorColor = Color(0xFFDC2626);
  static const Color _kErrorBg = Color(0xFFFEF2F2);

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy', 'fr').format(date);
  }

  String _formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ' ',
        );
  }

  @override
  Widget build(BuildContext context) {
    final steps = referral.steps;
    final isReversed = referral.isReversed;
    final isCredited = referral.isCredited;
    final isQualified = referral.isQualified;

    final _StepVisualState step1State = steps.professionalAccountActive
        ? _StepVisualState.done
        : _StepVisualState.active;

    final _StepVisualState step2State = steps.hasValidatedListing
        ? _StepVisualState.done
        : steps.professionalAccountActive
            ? _StepVisualState.active
            : _StepVisualState.locked;

    final _StepVisualState step3State = isReversed
        ? _StepVisualState.failed
        : steps.hasFirstPaidReservation
            ? _StepVisualState.done
            : steps.hasValidatedListing
                ? _StepVisualState.active
                : _StepVisualState.locked;

    final _StepVisualState step4State = isCredited
        ? _StepVisualState.done
        : isQualified
            ? _StepVisualState.active
            : _StepVisualState.locked;

    final rewardAmount = referral.rewardAmount ?? 5000;
    final invitedDate =
        _formatDate(referral.referredAt ?? referral.accountCreatedAt);
    final firstPaidDate = _formatDate(referral.firstPaidReservationAt);

    final String statusBadgeLabel = isReversed
        ? 'Non qualifié'
        : isQualified
            ? 'Qualifié'
            : 'En cours';
    final Color statusBadgeBg = isReversed
        ? _kErrorBg
        : isQualified
            ? _kSuccessBg
            : _kSoftBlue;
    final Color statusBadgeFg = isReversed
        ? _kErrorColor
        : isQualified
            ? _kSuccessColor
            : _kBrandBlue;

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
              onTap: () => Navigator.of(context).pop(),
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
          'Suivi de qualification',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _kTitleColor,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Carte en-tête filleul
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _kCardBorder),
                ),
                child: Row(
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
                        referral.initials,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            referral.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: _kTitleColor,
                            ),
                          ),
                          if (invitedDate.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              isSelfView
                                  ? 'Inscrit le $invitedDate'
                                  : 'Invité(e) le $invitedDate',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: _kMutedColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusBadgeBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        statusBadgeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusBadgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Carte timeline des 4 étapes
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _kCardBorder),
                ),
                child: Column(
                  children: [
                    _TimelineStepRow(
                      state: step1State,
                      title: 'Compte actif',
                      subtitle: steps.professionalAccountActive
                          ? 'Le compte professionnel est actif.'
                          : 'Le compte professionnel doit être actif.',
                      showLineBelow: true,
                      lineActive: steps.professionalAccountActive,
                    ),
                    _TimelineStepRow(
                      state: step2State,
                      title: 'Bien validé',
                      subtitle: steps.hasValidatedListing
                          ? '${referral.validatedListings > 0 ? referral.validatedListings : 1} bien${referral.validatedListings > 1 ? 's' : ''} validé${referral.validatedListings > 1 ? 's' : ''} par Immo Plus.'
                          : steps.professionalAccountActive
                              ? 'Un bien doit être publié et validé par Immo Plus.'
                              : 'Après l’activation du compte professionnel.',
                      showLineBelow: true,
                      lineActive: steps.hasValidatedListing,
                    ),
                    _TimelineStepRow(
                      state: step3State,
                      title: 'Première réservation payée',
                      subtitle: isReversed
                          ? 'Réservation annulée et remboursée : elle ne qualifie pas.'
                          : steps.hasFirstPaidReservation
                              ? (firstPaidDate.isNotEmpty
                                  ? 'Payée et confirmée le $firstPaidDate.'
                                  : 'Première réservation payée et confirmée.')
                              : steps.hasValidatedListing
                                  ? 'En attente. Seule la première réservation payée et confirmée sur un bien du filleul qualifie.'
                                  : "Après la validation d'un bien.",
                      showLineBelow: true,
                      lineActive: steps.hasFirstPaidReservation && !isReversed,
                    ),
                    _TimelineStepRow(
                      state: step4State,
                      title: isCredited
                          ? isSelfView
                              ? 'Récompense du parrain créditée'
                              : 'Récompense créditée'
                          : 'Récompense',
                      subtitle: isCredited
                          ? isSelfView
                              ? 'La récompense de ${_formatAmount(rewardAmount)} F a été créditée à votre parrain.'
                              : '+ ${_formatAmount(rewardAmount)} F dans votre coffre professionnel.'
                          : isReversed
                              ? 'Aucune récompense créditée.'
                              : 'Créditée après qualification.',
                      showLineBelow: false,
                      lineActive: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Bannière d'information en bas
              _buildBottomBanner(
                step1Done: steps.professionalAccountActive,
                step2Done: steps.hasValidatedListing,
                step3Done: steps.hasFirstPaidReservation,
                isCredited: isCredited,
                isReversed: isReversed,
                rewardAmount: rewardAmount,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBanner({
    required bool step1Done,
    required bool step2Done,
    required bool step3Done,
    required bool isCredited,
    required bool isReversed,
    required int rewardAmount,
  }) {
    if (isCredited) {
      return _bannerBox(
        bg: _kSuccessBg,
        icon: Icons.check_rounded,
        iconColor: _kSuccessColor,
        textColor: _kSuccessColor,
        text: isSelfView
            ? 'Qualifié : la récompense de ${_formatAmount(rewardAmount)} F a été créditée à votre parrain.'
            : 'Qualifié : ${_formatAmount(rewardAmount)} F ont été crédités une seule fois dans votre coffre professionnel.',
      );
    }

    if (isReversed) {
      return _bannerBox(
        bg: _kErrorBg,
        icon: Icons.cancel_outlined,
        iconColor: _kErrorColor,
        textColor: _kErrorColor,
        text:
            'Aucune récompense pour cette réservation. Le suivi reprend à la prochaine première réservation payée et confirmée.',
      );
    }

    if (step1Done && step2Done && step3Done) {
      return _bannerBox(
        bg: _kSuccessBg,
        icon: Icons.hourglass_top_rounded,
        iconColor: _kSuccessColor,
        textColor: _kSuccessColor,
        text: isSelfView
            ? 'Vos trois critères sont remplis. La récompense de votre parrain est en cours de traitement.'
            : 'Les trois critères sont remplis. Votre récompense est en cours de traitement.',
      );
    }

    final String nextAction;
    if (!step1Done) {
      nextAction = isSelfView
          ? 'Prochaine action : validation de votre compte professionnel par Immo Plus.'
          : 'Prochaine action : le compte de votre filleul doit être actif. Rien à faire de votre côté.';
    } else if (!step2Done) {
      nextAction = isSelfView
          ? 'Prochaine action : publiez et faites valider au moins un bien sur Immo Plus.'
          : 'Prochaine action : en attente de la validation du bien de votre filleul par Immo Plus. Rien à faire de votre côté.';
    } else {
      nextAction = isSelfView
          ? 'Prochaine action : obtenez une première réservation payée et confirmée sur votre bien.'
          : 'Prochaine action : votre filleul doit obtenir une première réservation payée et confirmée.';
    }

    return _bannerBox(
      bg: _kSoftBlue,
      icon: Icons.access_time_rounded,
      iconColor: _kBrandBlue,
      textColor: _kBrandBlue,
      text: nextAction,
    );
  }

  Widget _bannerBox({
    required Color bg,
    required IconData icon,
    required Color iconColor,
    required Color textColor,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.state,
    required this.title,
    required this.subtitle,
    required this.showLineBelow,
    required this.lineActive,
  });

  final _StepVisualState state;
  final String title;
  final String subtitle;
  final bool showLineBelow;
  final bool lineActive;

  @override
  Widget build(BuildContext context) {
    final bool isMuted = state == _StepVisualState.locked;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                _buildDot(),
                if (showLineBelow)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: lineActive
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLineBelow ? 20 : 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: isMuted
                          ? const Color(0xFF9CA3AF)
                          : const Color(0xFF121826),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot() {
    switch (state) {
      case _StepVisualState.done:
        return Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: Color(0xFF16A34A),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 17),
        );
      case _StepVisualState.active:
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFF59E0B), width: 1.4),
          ),
          child: const Icon(
            Icons.access_time_rounded,
            color: Color(0xFFD97706),
            size: 16,
          ),
        );
      case _StepVisualState.failed:
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFDC2626), width: 1.4),
          ),
          child: const Icon(
            Icons.close_rounded,
            color: Color(0xFFDC2626),
            size: 16,
          ),
        );
      case _StepVisualState.locked:
        return Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: Color(0xFFF3F4F6),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            color: Color(0xFF9CA3AF),
            size: 15,
          ),
        );
    }
  }
}
