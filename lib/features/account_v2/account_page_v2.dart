import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/foundation.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/constantes/app_colors.dart';
import 'package:immoplus_pro/cubits/authentification/delete_account_cubit.dart';
import 'package:immoplus_pro/cubits/authentification/delete_account_cubit_state.dart';
import 'package:app_settings/app_settings.dart';
import 'package:immoplus_pro/core/injection.dart';
import 'package:immoplus_pro/data/enums/analytics_enums.dart';
import 'package:immoplus_pro/services/analytics_service.dart';
import 'package:immoplus_pro/features/test/crashlytics_qa_test_modal.dart';
import 'package:immoplus_pro/services/notification_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:immoplus_pro/data/schemas/user_model_schema.dart';
import 'package:immoplus_pro/features/account/widgets/edit_account.dart';
import 'package:immoplus_pro/features/account/widgets/edit_identity_documents.dart';
import 'package:immoplus_pro/features/account_v2/widgets/profile_completion_card.dart';
import 'package:immoplus_pro/features/certification/models/certification_model.dart';
import 'package:immoplus_pro/features/certification/pages/certification_page.dart';
import 'package:immoplus_pro/features/certification/repositories/certification_repository.dart';
import 'package:immoplus_pro/features/home_page/pages/general_condition_page.dart';
import 'package:immoplus_pro/features/contact_change/view/change_credentials_page.dart';
import 'package:immoplus_pro/features/ratings/pages/ratings_history_page.dart';
import 'package:immoplus_pro/features/referral/pages/pro_referral_page.dart';
import 'package:immoplus_pro/gen/assets.gen.dart';
import 'package:immoplus_pro/utils/easy_loading_handler.dart';
import 'package:immoplus_pro/utils/session_manager.dart';
import 'package:immoplus_pro/utils/utils.dart';

class AccountPageV2 extends StatefulWidget {
  const AccountPageV2({super.key});

  static String name = 'ACCOUNT_PAGE_V2';
  static const String routePath = '/account_v2';

  @override
  State<AccountPageV2> createState() => _AccountPageV2State();
}

class _AccountPageV2State extends State<AccountPageV2>
    with WidgetsBindingObserver {
  final sessionManager = SessionManager();
  UserModelSchema? currentUser;
  bool _notificationsEnabled = false;
  CertificationModel? _certificationData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    currentUser = sessionManager.currentUser;
    _refreshNotificationStatus();
    _loadCertification();
    getIt<AnalyticsService>().logCertificationBannerViewed(
        placement: CertificationPlacement.account);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNotificationStatus();
    }
  }

  Future<void> _refreshNotificationStatus() async {
    if (!mounted) return;

    final status = await Permission.notification.status;
    final osGranted = status.isGranted || status.isProvisional;
    if (osGranted) {
      getIt<NotificationService>().suscribeCurrentUser();
    }

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = osGranted;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    final status = await Permission.notification.status;

    // Tant que la permission n'a jamais été refusée définitivement, on
    // affiche la demande système : sur Android 13+ et iOS, les réglages de
    // l'app n'exposent pas le switch avant cette première demande.
    if (value && status.isDenied) {
      await Permission.notification.request();
      await _refreshNotificationStatus();
      return;
    }

    await AppSettings.openAppSettings(type: AppSettingsType.notification);
  }

  /// Échec silencieux : la tuile Certification retombe sur un état neutre
  /// (icône primaire, pas de score affiché) si l'appel échoue.
  Future<void> _loadCertification() async {
    try {
      final data = await CertificationRepository.getMyCertification();
      if (!mounted) return;
      setState(() => _certificationData = data);
    } catch (_) {}
  }

  /// Mêmes paliers que sur la page Certification (Or/Argent/Bronze) pour
  ({String name, Color color}) _certificationLevel(int score) {
    if (score >= 85) return (name: 'Or', color: AppColors.gold400);
    if (score >= 70) return (name: 'Argent', color: const Color(0xFFC0C0C0));
    if (score >= 50) return (name: 'Bronze', color: const Color(0xFFCD7F32));
    if (score > 0) return (name: 'Novice', color: Colors.orange);
    return (name: 'Non démarré', color: AppColors.primary);
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEAEDER BLEU
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                bottom: 30,
                left: 20,
                right: 20,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    backgroundImage: (currentUser?.avatar != null)
                        ? CachedNetworkImageProvider(
                            Utils.getImagePath(id: currentUser!.avatar!))
                        : const NetworkImage(
                                "https://static.vecteezy.com/system/resources/previews/005/129/844/non_2x/profile-user-icon-isolated-on-white-background-eps10-free-vector.jpg")
                            as ImageProvider,
                  ),
                  const Gap(15),
                  Text(
                    currentUser!.greetingText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(5),
                  const Text(
                    "Bienvenue dans votre dashboard",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const Gap(30),

            // CARTE : Complétion du profil (masquée une fois le profil complet)
            if (_certificationData != null &&
                !_certificationData!.verificationsProfil.isComplete) ...[
              ProfileCompletionCard(
                verifications: _certificationData!.verificationsProfil,
              ),
              const Gap(25),
            ],

            // SECTION 1 : Propriétés
            // _buildSection(
            //   title: "Propriétés",
            //   children: [
            //     _buildActionItem(
            //       icon: ImmoIcons.resi,
            //       title: "Mes résidences",
            //       onTap: () => context.pushNamed(ResidencesPage.name),
            //     ),
            //     _buildActionItem(
            //       icon: FontAwesomeIcons.treeCity,
            //       title: "Biens immobiliers",
            //       onTap: () => context.pushNamed(EstatesPage.name),
            //       isLast: currentUser?.roleName == Roles.customer.name,
            //     ),
            //     if (currentUser?.roleName != Roles.customer.name)
            //       _buildActionItem(
            //         icon: FontAwesomeIcons.couch,
            //         title: "Mes meubles",
            //         onTap: () => context.pushNamed(FurnituresPage.name),
            //         isLast: true,
            //       ),
            //   ],
            // ),

            // const Gap(25),

            // // SECTION 2 : Historiques
            // _buildSection(
            //   title: "Historiques et réservations",
            //   children: [
            //     _buildActionItem(
            //       icon: Icons.pending_actions_outlined,
            //       title: "Réservations en attente",
            //       onTap: () => context.push(PendingReservationsPage.route()),
            //     ),
            //     _buildActionItem(
            //       icon: FontAwesomeIcons.suitcaseRolling,
            //       title: "Historique des réservations",
            //       onTap: () => context.pushNamed(BookingHistoryPage.name),
            //     ),
            //     _buildActionItem(
            //       icon: FontAwesomeIcons.route,
            //       title: "Historique des visites",
            //       onTap: () => context.pushNamed(VisitHistoryPage.name),
            //       isLast: true,
            //     ),
            //   ],
            // ),

            const Gap(25),

            // SECTION : Certification
            _buildSection(
              title: "Certification",
              children: [
                _buildCertificationTile(),
              ],
            ),

            const Gap(25),

            // SECTION : Parrainage
            _buildSection(
              title: "Parrainage",
              children: [
                _buildActionItem(
                  icon: 'assets/svgs/gift.svg',
                  title: "Parrainage pro",
                  onTap: () => context.pushNamed(ProReferralPage.name),
                  isLast: true,
                ),
              ],
            ),

            const Gap(25),

            // SECTION : Notifications
            _buildSection(
              title: "Notifications",
              children: [
                _buildNotificationToggle(),
              ],
            ),

            const Gap(25),

            // SECTION : Avis et Évaluations
            _buildSection(
              title: "Avis & Évaluations",
              children: [
                _buildActionItem(
                  icon: Assets.svgs.icons.star,
                  title: "Historique des évaluations",
                  onTap: () => context.push(RatingsHistoryPage.routePath()),
                  isLast: true,
                ),
              ],
            ),

            const Gap(25),

            // SECTION 3 : Paramètres de compte
            _buildSection(
              title: "Paramètres de compte",
              children: [
                _buildActionItem(
                  icon: Assets.svgs.userEdit,
                  title: "Modifier mes informations",
                  onTap: () async {
                    await context.pushNamed(EditAccount.name);
                    currentUser = sessionManager.currentUser;
                    if (mounted) setState(() {});
                  },
                ),
                _buildActionItem(
                  icon: Assets.svgs.icons.securitySafe,
                  title: "Modifier mes documents",
                  onTap: () async {
                    await context.pushNamed(EditIdentityDocuments.name);
                    currentUser = sessionManager.currentUser;
                    if (mounted) setState(() {});
                  },
                ),
                _buildActionItem(
                  icon: Assets.svgs.userSquare,
                  title: "Changer mes identifiants de connexion",
                  onTap: () => context.pushNamed(ChangeCredentialsPage.name),
                ),
                _buildActionItem(
                  icon: Assets.svgs.documentText,
                  title: "Conditions générales d'utilisation",
                  onTap: () {
                    showModalBottomSheet(
                      useRootNavigator: true,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      isScrollControlled: true,
                      showDragHandle: true,
                      context: context,
                      builder: (context) => const FractionallySizedBox(
                          heightFactor: 0.9, child: GeneralConditionPage()),
                    );
                  },
                  isLast: kReleaseMode,
                ),
                if (!kReleaseMode)
                  _buildActionItem(
                    iconData: Iconsax.danger,
                    title: "Crashlytics Test (DEV/QA)",
                    onTap: () => CrashlyticsQaTestModal.show(context),
                    isLast: true,
                  ),
              ],
            ),

            const Gap(40),

            // DÉCONNEXION
            Center(
              child: TextButton.icon(
                onPressed: _showLogoutDialog,
                icon: const Icon(Iconsax.logout, color: Colors.redAccent),
                label: const Text(
                  "Déconnexion",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const Gap(15),

            Center(
              child: TextButton(
                onPressed: _showDeleteAccountDialog,
                child: const Text(
                  "Supprimer mon compte",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Gap(25 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
      {required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.slate800,
            ),
          ),
        ),
        const Gap(15),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationToggle() {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        child: SvgPicture.asset(
          'assets/icons/notification-bing.svg',
          width: 14,
          height: 14,
          colorFilter: ColorFilter.mode(
            _notificationsEnabled ? AppColors.primary : Colors.grey,
            BlendMode.srcIn,
          ),
        ),
      ),
      title: const Text(
        "Activer les notifications",
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.black87,
        ),
      ),
      trailing: Switch.adaptive(
        value: _notificationsEnabled,
        onChanged: _toggleNotifications,
        activeColor: Colors.white,
        activeTrackColor: AppColors.primary,
      ),
    );
  }

  Widget _buildCertificationTile() {
    final data = _certificationData;
    final level = _certificationLevel(data?.scoreTotal ?? 0);

    return ListTile(
      onTap: () {
        getIt<AnalyticsService>().logCertificationBannerTapped(
            placement: CertificationPlacement.account);
        context.pushNamed(CertificationPage.name);
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: level.color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: SvgPicture.asset(
            "assets/svgs/verify.svg",
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(level.color, BlendMode.srcIn),
          ),
        ),
      ),
      title: const Text(
        "Certification",
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        data != null
            ? '${data.scoreTotal}/100 · ${level.name}'
            : "Renforcez la confiance des locataires",
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildActionItem({
    String? icon,
    IconData? iconData,
    required String title,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
          leading: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: iconData != null
                  ? Icon(iconData, color: AppColors.primary, size: 22)
                  : SvgPicture.asset(icon!),
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.black87,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: AppColors.primary,
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 0.5,
            color: Colors.grey.shade300,
            indent: 70,
            endIndent: 20,
          ),
      ],
    );
  }

  void _showLogoutDialog() {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return CupertinoAlertDialog(
          title: const Text('Déconnexion'),
          content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Annuler'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                EasyLoadingHandler.showLoadingToast(
                  text: "Déconnexion en cours...",
                );
                try {
                  await SessionManager().logout();
                } finally {
                  EasyLoadingHandler.hideLoadingToast();
                }
              },
              child: const Text('Déconnexion'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return BlocProvider(
          create: (context) => DeleteAccountCubit(),
          child: BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
            listener: (context, state) {
              state.maybeWhen(
                success: () async {
                  Navigator.of(dialogContext).pop();
                  await SessionManager().logout();
                },
                orElse: () {},
              );
            },
            builder: (context, state) {
              return CupertinoAlertDialog(
                title: const Text('Suppression de compte'),
                content: const Text(
                  'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible.',
                ),
                actions: <Widget>[
                  CupertinoDialogAction(
                    isDefaultAction: true,
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text('Annuler'),
                  ),
                  CupertinoDialogAction(
                    isDestructiveAction: true,
                    onPressed: state.maybeWhen(
                      loading: () => null,
                      orElse: () => () {
                        context.read<DeleteAccountCubit>().deleteAccount();
                      },
                    ),
                    child: state.maybeWhen(
                      loading: () => const CupertinoActivityIndicator(),
                      orElse: () => const Text('Oui, supprimer'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
