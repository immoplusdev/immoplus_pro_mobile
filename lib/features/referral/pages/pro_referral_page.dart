import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/features/referral/logic/pro_referral_cubit.dart';
import 'package:immoplus_pro/features/referral/pages/pro_referral_qualification_page.dart';
import 'package:immoplus_pro/features/referral/pages/pro_referral_rewards_page.dart';
import 'package:share_plus/share_plus.dart';

/// Écran « Parrainage pro » (Capture 1).
class ProReferralPage extends StatelessWidget {
  const ProReferralPage({super.key});

  static const String name = 'pro_referral_page';
  static const String routePath = '/pro-referral';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProReferralCubit>(
      create: (_) => ProReferralCubit()..load(),
      child: const _ProReferralView(),
    );
  }
}

class _ProReferralView extends StatelessWidget {
  const _ProReferralView();

  static const Color _kBrandBlue = Color(0xFF213EEB);
  static const Color _kCardBorder = Color(0xFFE6E8EF);
  static const Color _kCodeBg = Color(0xFFF1F4FF);
  static const Color _kCodeBorder = Color(0xFF93A8F5);
  static const Color _kSoftBlue = Color(0xFFEEF2FF);
  static const Color _kTitleColor = Color(0xFF121826);
  static const Color _kMutedColor = Color(0xFF6B7280);
  static const Color _kSuccessColor = Color(0xFF16A34A);

  String _formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ' ',
        );
  }

  Future<void> _copyCode(String code) async {
    if (code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    EasyLoading.showToast(
      'Code PRO copié dans le presse-papiers',
      toastPosition: EasyLoadingToastPosition.bottom,
    );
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
              onTap: () => context.pop(),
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
          'Parrainage pro',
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
            return RefreshIndicator(
              color: _kBrandBlue,
              onRefresh: () => context.read<ProReferralCubit>().load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeroBanner(),
                    const SizedBox(height: 18),
                    _buildCodeCard(context, state),
                    const SizedBox(height: 18),
                    _buildConditionsCard(),
                    const SizedBox(height: 18),
                    _buildTrackingCard(context, state),
                    if (state.selfStatus?.isReferred == true) ...[
                      const SizedBox(height: 12),
                      _buildSelfStatusCard(context, state),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kBrandBlue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.building_4,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Invitez un pro, gagnez 5 000 F',
                  style: TextStyle(
                    fontSize: 18.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Récompense configurée : 5 000 F, créditée une seule fois lorsque votre filleul est qualifié, dans votre coffre professionnel.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeCard(BuildContext context, ProReferralState state) {
    final code = state.codeModel?.code ?? '';
    final shareText = state.codeModel?.shareText ?? '';
    final isLoading = state.isLoading && code.isEmpty;
    final hasError = state.status == ProReferralLoadStatus.error && code.isEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Votre code PRO',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: _kMutedColor,
            ),
          ),
          const SizedBox(height: 14),
          DottedBorder(
            color: _kCodeBorder,
            strokeWidth: 1.5,
            dashPattern: const [6, 5],
            borderType: BorderType.RRect,
            radius: const Radius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: _kCodeBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: _kBrandBlue,
                        ),
                      )
                    : hasError
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.errorMessage ??
                                    'Impossible de charger votre code PRO.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () =>
                                    context.read<ProReferralCubit>().load(),
                                child: const Text(
                                  'Réessayer',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _kBrandBlue,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              code.isNotEmpty ? code : '—',
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                                color: _kTitleColor,
                              ),
                            ),
                          ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: code.isEmpty ? null : () => _copyCode(code),
                    icon: const Icon(Iconsax.copy, size: 18),
                    label: const Text(
                      'Copier',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _kBrandBlue,
                      side: const BorderSide(color: _kBrandBlue, width: 1.3),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Builder(
                  builder: (buttonContext) => SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: shareText.isEmpty
                          ? null
                          : () => _shareCode(buttonContext, shareText),
                      icon: const Icon(Iconsax.send_2, size: 18),
                      label: const Text(
                        'Partager',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConditionsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Conditions de qualification',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _kTitleColor,
            ),
          ),
          const SizedBox(height: 14),
          _conditionRow('Compte professionnel du filleul validé'),
          const SizedBox(height: 10),
          _conditionRow('Au moins un bien validé'),
          const SizedBox(height: 10),
          _conditionRow('Première réservation payée et confirmée sur son bien'),
        ],
      ),
    );
  }

  Widget _conditionRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.check_rounded,
            size: 18,
            color: _kSuccessColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.35,
              color: Color(0xFF4B5563),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingCard(BuildContext context, ProReferralState state) {
    final pending = state.pendingCount;
    final pendingLabel =
        '$pending filleul${pending > 1 ? 's' : ''} en cours';
    final balanceLabel = '${_formatAmount(state.rewards.balance)} F';
    final cubit = context.read<ProReferralCubit>();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider<ProReferralCubit>.value(
                value: cubit,
                child: const ProReferralRewardsPage(),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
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
                child: const Icon(
                  Iconsax.people,
                  color: _kBrandBlue,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Suivi et récompenses',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _kTitleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$pendingLabel · coffre pro : $balanceLabel',
                      style: const TextStyle(
                        fontSize: 13,
                        color: _kMutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _kTitleColor,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelfStatusCard(BuildContext context, ProReferralState state) {
    final selfStatus = state.selfStatus!;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProReferralQualificationPage(
                referral: selfStatus.toReferralItem(displayName: 'Mon compte pro'),
                isSelfView: true,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _kCardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: _kSoftBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.verify,
                  color: _kBrandBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mon suivi de qualification',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: _kTitleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Code parrain : ${selfStatus.code}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _kMutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _kTitleColor,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
