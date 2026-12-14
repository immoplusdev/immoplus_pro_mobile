import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_models.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_repository.dart';

enum ProReferralLoadStatus { initial, loading, loaded, error }

class ProReferralState {
  const ProReferralState({
    this.status = ProReferralLoadStatus.initial,
    this.codeModel,
    this.referralsPage = ProReferralsPageModel.empty,
    this.rewards = ProReferralRewardsModel.empty,
    this.selfStatus,
    this.errorMessage,
  });

  final ProReferralLoadStatus status;
  final ProReferralCodeModel? codeModel;
  final ProReferralsPageModel referralsPage;
  final ProReferralRewardsModel rewards;
  final ProReferralSelfStatus? selfStatus;
  final String? errorMessage;

  bool get isLoading => status == ProReferralLoadStatus.loading;

  List<ProReferralItem> get referrals => referralsPage.items;

  int get pendingCount => referrals
      .where((e) => e.status == ProReferralStatus.pending)
      .length;

  ProReferralState copyWith({
    ProReferralLoadStatus? status,
    ProReferralCodeModel? codeModel,
    ProReferralsPageModel? referralsPage,
    ProReferralRewardsModel? rewards,
    ProReferralSelfStatus? selfStatus,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProReferralState(
      status: status ?? this.status,
      codeModel: codeModel ?? this.codeModel,
      referralsPage: referralsPage ?? this.referralsPage,
      rewards: rewards ?? this.rewards,
      selfStatus: selfStatus ?? this.selfStatus,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProReferralCubit extends Cubit<ProReferralState> {
  ProReferralCubit({ProReferralRepository? repository})
      : _repository = repository ?? ProReferralRepository(),
        super(const ProReferralState());

  final ProReferralRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ProReferralLoadStatus.loading, clearError: true));
    try {
      final codeFuture = _repository.getMyCode();
      final referralsFuture = _repository
          .getMyReferrals(page: 1, limit: 50)
          .catchError((_) => ProReferralsPageModel.empty);
      final rewardsFuture = _repository
          .getMyRewards(page: 1, limit: 50)
          .catchError((_) => ProReferralRewardsModel.empty);
      final selfStatusFuture = _repository
          .getMyStatus()
          .then<ProReferralSelfStatus?>((v) => v)
          .catchError((_) => null);

      final results = await Future.wait<Object?>([
        codeFuture,
        referralsFuture,
        rewardsFuture,
        selfStatusFuture,
      ]);

      emit(state.copyWith(
        status: ProReferralLoadStatus.loaded,
        codeModel: results[0] as ProReferralCodeModel,
        referralsPage: results[1] as ProReferralsPageModel,
        rewards: results[2] as ProReferralRewardsModel,
        selfStatus: results[3] as ProReferralSelfStatus?,
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: ProReferralLoadStatus.error,
        errorMessage:
            'Impossible de charger votre code de parrainage professionnel.',
      ));
    }
  }
}
