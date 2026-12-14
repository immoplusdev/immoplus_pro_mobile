import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_models.dart';
import 'package:immoplus_pro/features/referral/logic/pro_referral_cubit.dart';
import 'package:immoplus_pro/features/referral/pages/pro_referral_qualification_page.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

enum _RewardFilter { all, credited, pending, reversed }

/// Écran « Récompenses pro » (Capture 4 : historique filtrable + état vide).
class ProReferralRewardsPage extends StatefulWidget {
  const ProReferralRewardsPage({super.key});

  @override
  State<ProReferralRewardsPage> createState() => _ProReferralRewardsPageState();
}

class _ProReferralRewardsPageState extends State<ProReferralRewardsPage> {
  static const Color _kBrandBlue = Color(0xFF213EEB);
  static const Color _kCardBorder = Color(0xFFE6E8EF);
  static const Color _kSoftBlue = Color(0xFFEEF2FF);
  static const Color _kTitleColor = Color(0xFF121826);
  static const Color _kMutedColor = Color(0xFF6B7280);
  static const Color _kSuccessColor = Color(0xFF16A34A);
  static const Color _kSuccessBg = Color(0xFFECFDF5);
  static const Color _kPendingColor = Color(0xFFD97706);
  static const Color _kPendingBg = Color(0xFFFEF3C7);
  static const Color _kErrorColor = Color(0xFFDC2626);
  static const Color _kErrorBg = Color(0xFFFEF2F2);

  _RewardFilter _filter = _RewardFilter.all;

  String _formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ' ',
        );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy', 'fr').format(date);
  }

  Future<void> _shareCode(BuildContext buttonContext, String shareText) async {
    if (shareText.isEmpty) return;

    Rect shareOrigin;
    final box = buttonContext.findRenderObject() as RenderBox?;
    if (box != null &&
        box.hasSize &&
        box.size.width > 0 &&
        box.size.height > 0) {
      shareOrigin = box.localToGlobal(Offset.zero) & box.size;
    } else {
      final size = MediaQuery.sizeOf(buttonContext);
      shareOrigin = Rect.fromLTWH(
        0,
        0,
        size.width > 0 ? size.width : 1,
        size.height > 0 ? size.height / 2 : 1,
      );
    }

    await Share.share(
      shareText,
      subject: 'Parrainage ImmoPlus Pro',
      sharePositionOrigin: shareOrigin,
    );
  }

  List<ProReferralItem> _filtered(List<ProReferralItem> items) {
    switch (_filter) {
      case _RewardFilter.all:
        return items;
      case _RewardFilter.credited:
        return items.where((e) => e.isCredited).toList();
      case _RewardFilter.pending:
        return items
            .where((e) => !e.isCredited && !e.isReversed)
            .toList();
      case _RewardFilter.reversed:
        return items.where((e) => e.isReversed).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Récompenses pro',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _kTitleColor,
          ),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<ProReferralCubit, ProReferralState>(
          builder: (context, state) {
            final balance = state.rewards.balance;
            final allReferrals = state.referrals;
            final filteredReferrals = _filtered(allReferrals);
            final shareText = state.codeModel?.shareText ?? '';

            if (allReferrals.isEmpty && state.rewards.items.isEmpty) {
              return _buildEmptyLayout(context, balance, shareText);
            }

            return RefreshIndicator(
              color: _kBrandBlue,
              onRefresh: () => context.read<ProReferralCubit>().load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildBalanceCard(balance, showEmptySubtitle: false),
                    const SizedBox(height: 18),
                    _buildFilterRow(),
                    const SizedBox(height: 22),
                    const Text(
                      'Historique',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: _kTitleColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (filteredReferrals.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'Aucun filleul dans cette catégorie.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                    else
                      ...filteredReferrals.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildHistoryItem(context, item),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyLayout(
    BuildContext context,
    int balance,
    String shareText,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBalanceCard(balance, showEmptySubtitle: true),
          const Spacer(),
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: _kSoftBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.people,
                color: _kBrandBlue,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Aucun filleul qualifié',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: _kTitleColor,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'Invitez un professionnel avec votre code PRO. Vous êtes récompensé après sa première réservation payée et confirmée.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: _kMutedColor,
              ),
            ),
          ),
          const Spacer(),
          Builder(
            builder: (buttonContext) => SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: shareText.isEmpty
                    ? null
                    : () => _shareCode(buttonContext, shareText),
                icon: const Icon(Iconsax.send_2, size: 19),
                label: const Text(
                  'Partager mon code PRO',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kBrandBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(int balance, {required bool showEmptySubtitle}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kBrandBlue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Coffre professionnel',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_formatAmount(balance)} F',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          if (showEmptySubtitle && balance == 0) ...[
            const SizedBox(height: 6),
            Text(
              'Aucun crédit pour le moment',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip(_RewardFilter.all, 'Tous'),
          const SizedBox(width: 8),
          _filterChip(_RewardFilter.credited, 'Crédités'),
          const SizedBox(width: 8),
          _filterChip(_RewardFilter.pending, 'En attente'),
          const SizedBox(width: 8),
          _filterChip(_RewardFilter.reversed, 'Inversés'),
        ],
      ),
    );
  }

  Widget _filterChip(_RewardFilter value, String label) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _kBrandBlue : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? _kBrandBlue : _kCardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, ProReferralItem item) {
    final isCredited = item.isCredited;
    final isReversed = item.isReversed;
    final amount = item.rewardAmount ?? 5000;

    final Color iconBg = isCredited
        ? _kSuccessBg
        : isReversed
            ? _kErrorBg
            : _kPendingBg;
    final Color iconColor = isCredited
        ? _kSuccessColor
        : isReversed
            ? _kErrorColor
            : _kPendingColor;
    final IconData icon = isCredited
        ? Icons.check_rounded
        : isReversed
            ? Icons.replay_rounded
            : Icons.access_time_rounded;

    final String badgeLabel = isCredited
        ? 'Crédité'
        : isReversed
            ? 'Inversé'
            : 'En attente';

    final String dateText = _formatDate(
      item.firstPaidReservationAt ?? item.referredAt ?? item.accountCreatedAt,
    );

    final String subtitle;
    if (isCredited) {
      subtitle = dateText.isNotEmpty
          ? 'Filleul qualifié · $dateText'
          : 'Filleul qualifié';
    } else if (isReversed) {
      subtitle = "Réservation remboursée · conservé dans l'historique";
    } else if (!item.steps.professionalAccountValidated) {
      subtitle = dateText.isNotEmpty
          ? 'Compte en cours de validation · $dateText'
          : 'Compte en cours de validation';
    } else if (!item.steps.hasValidatedListing) {
      subtitle = dateText.isNotEmpty
          ? 'En attente d’un bien validé · $dateText'
          : 'En attente d’un bien validé';
    } else {
      subtitle = dateText.isNotEmpty
          ? 'Première réservation à confirmer · $dateText'
          : 'Première réservation à confirmer';
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProReferralQualificationPage(referral: item),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _kCardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: _kTitleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: _kMutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isCredited
                        ? '+ ${_formatAmount(amount)} F'
                        : '${_formatAmount(amount)} F',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isReversed ? _kMutedColor : _kTitleColor,
                      decoration: isReversed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: iconColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
