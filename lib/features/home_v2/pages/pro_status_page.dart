import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/constantes/app_colors.dart';
import 'package:immoplus_pro/core/injection.dart';
import 'package:immoplus_pro/data/models/reliability/reliability_warning.dart';
import 'package:immoplus_pro/data/models/reliability/pro_reliability_snapshot.dart';
import 'package:immoplus_pro/features/home_v2/widgets/reliability_warning_card.dart';
import 'package:immoplus_pro/data/repositories/pro_reliability_repository.dart';
import 'package:immoplus_pro/features/certification/cubits/certification_cubit.dart';
import 'package:immoplus_pro/features/certification/pages/certification_page.dart';
import 'package:immoplus_pro/features/owner_stats/presentation/pages/owner_stats_page.dart';
import 'package:immoplus_pro/features/residence_detail/residence_details_page_v2.dart';

class ProStatusPage extends StatefulWidget {
  const ProStatusPage({super.key, this.initialWarnings = const []});

  static const name = 'PRO_STATUS';
  static const routePath = '/pro-status';

  final List<ReliabilityWarning> initialWarnings;

  @override
  State<ProStatusPage> createState() => _ProStatusPageState();
}

class _ProStatusPageState extends State<ProStatusPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _reliabilityRepository = ProReliabilityRepository();
  late List<ReliabilityWarning> _warnings;
  ProReliabilitySnapshot? _snapshot;
  bool _loadingWarnings = false;
  bool _warningsFailed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
    _warnings = widget.initialWarnings;
    _loadWarnings();
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadWarnings() async {
    if (_loadingWarnings) return;
    setState(() {
      _loadingWarnings = true;
      _warningsFailed = false;
    });
    try {
      final snapshot = await _reliabilityRepository.fetchSnapshot();
      if (mounted) {
        setState(() {
          _snapshot = snapshot;
          _warnings = snapshot.warnings;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _warningsFailed = true);
    } finally {
      if (mounted) setState(() => _loadingWarnings = false);
    }
  }

  Future<void> _contestIncident(String id) async {
    final controller = TextEditingController();
    final message = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contester cet incident'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 2000,
          maxLines: 4,
          decoration:
              const InputDecoration(hintText: 'Expliquez ce qui s’est passé'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Envoyer')),
        ],
      ),
    );
    controller.dispose();
    if (message == null || message.isEmpty || !mounted) return;
    try {
      await _reliabilityRepository.contestIncident(id, message);
      await _loadWarnings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contestation envoyée')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’envoyer la contestation')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text('Statut pro',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 15, 12, 12),
              child: Row(
                children: [
                  _buildTabChip('Certification', 0),
                  _buildTabChip('Avertissements', 1,
                      count: _snapshot?.currentWarnings.length ??
                          _warnings.length),
                  _buildTabChip('Statistiques', 2),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                BlocProvider(
                  create: (_) => getIt<CertificationCubit>(),
                  child: const CertificationPage(embedded: true),
                ),
                _buildWarningsTab(),
                const OwnerStatsPage(embedded: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip(String label, int index, {int count = 0}) {
    final selected = _tabController.index == index;
    return GestureDetector(
      onTap: () => _tabController.animateTo(index),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          border: Border.all(
              color: selected ? AppColors.primary : Colors.blue.shade100),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.primary,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                )),
            if (count > 0) ...[
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.primaryLite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : AppColors.primary,
                    )),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWarningsTab() {
    if (_loadingWarnings && _snapshot == null && _warnings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_warningsFailed && _snapshot == null && _warnings.isEmpty) {
      return Center(
          child: TextButton.icon(
        onPressed: _loadWarnings,
        icon: const Icon(Iconsax.refresh),
        label: const Text('Réessayer de charger les avertissements'),
      ));
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadWarnings,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (_snapshot != null) ...[
            _buildScore(_snapshot!),
            const SizedBox(height: 20),
          ],
          if (_warnings.isEmpty) ...[
            _buildEmptyWarnings(),
            const SizedBox(height: 12),
          ] else ...[
            Text('Événements',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
            const SizedBox(height: 12),
            for (final warning in _warnings) ...[
              ReliabilityWarningCard(
                warning: warning,
                onContest: _contestIncident,
                onViewResidence: (id) => context.pushNamed(
                    ResidenceDetailsPageV2.name,
                    pathParameters: {'id': id}),
              ),
              const SizedBox(height: 10),
            ],
          ],
          if (_snapshot != null) _buildRecovery(_snapshot!),
        ],
      ),
    );
  }

  Widget _buildEmptyWarnings() {
    return Column(children: [
      const SizedBox(height: 22),
      Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.primaryLite,
          shape: BoxShape.circle,
        ),
        child: Icon(Iconsax.shield_tick, size: 36, color: AppColors.primary),
      ),
      const SizedBox(height: 16),
      Text('Aucun avertissement',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.primary)),
      const SizedBox(height: 7),
      const Text(
          'Votre activité ne présente aucun point à vérifier. En cas de perte de points, voici comment améliorer votre score.',
          textAlign: TextAlign.center,
          style:
              TextStyle(fontSize: 13, height: 1.45, color: Color(0xFF667085))),
    ]);
  }

  Widget _buildRecovery(ProReliabilitySnapshot snapshot) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_warnings.isNotEmpty) ...[
        Text('Améliorer mon score',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.primary)),
        const SizedBox(height: 7),
        const Text(
          'Voici les actions qui peuvent vous aider à regagner des points.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF667085)),
        ),
      ],
      if (snapshot.recoveryActions.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text('Jusqu’à +${snapshot.pointsPerCycle} points par cycle',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.successDark)),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: List.generate(snapshot.recoveryActions.length, (index) {
              final action = snapshot.recoveryActions[index];
              return Column(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: action.done
                              ? AppColors.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: action.done
                                ? AppColors.primary
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: action.done
                            ? const Icon(Iconsax.tick_circle,
                                size: 17, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(action.label,
                            style: TextStyle(
                              fontSize: 14,
                              color: action.done
                                  ? Colors.black87
                                  : Colors.grey.shade600,
                              fontWeight: action.done
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            )),
                      ),
                    ],
                  ),
                ),
                if (index != snapshot.recoveryActions.length - 1)
                  Divider(
                    height: 1,
                    color: AppColors.primary.withValues(alpha: 0.08),
                  ),
              ]);
            }),
          ),
        ),
      ],
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.current.warningLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Iconsax.info_circle, size: 20, color: AppColors.warningDark),
          const SizedBox(width: 10),
          const Expanded(
              child: Text(
            'Une perte importante de points peut réduire la visibilité de vos résidences, puis suspendre votre compte des recherches.',
            style:
                TextStyle(fontSize: 12, height: 1.45, color: Color(0xFF59350E)),
          )),
        ]),
      ),
    ]);
  }

  Widget _buildScore(ProReliabilitySnapshot snapshot) {
    final maxPoints = snapshot.maxPoints > 0 ? snapshot.maxPoints : 100;
    final percentage = (snapshot.points / maxPoints).clamp(0.0, 1.0);
    final levelColor = snapshot.level >= 3
        ? AppColors.error
        : snapshot.level > 0
            ? AppColors.warningDark
            : AppColors.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Score d’avertissement',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${snapshot.points}',
                    style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        height: 1)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: Text('/$maxPoints',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Iconsax.shield_tick, size: 14, color: levelColor),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(snapshot.levelLabel,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: levelColor)),
                        ),
                      ]),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: percentage),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 12,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ),
              if (!snapshot.active || !snapshot.enforced) ...[
                const SizedBox(height: 12),
                const Text('Programme en observation',
                    style: TextStyle(fontSize: 12, color: Color(0xFF667085))),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
