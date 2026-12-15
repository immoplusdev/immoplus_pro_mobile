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
  const ProStatusPage({
    super.key,
    this.initialWarnings = const [],
    this.initialTabIndex = 1,
  });

  static const name = 'PRO_STATUS';
  static const routePath = '/pro-status';

  final List<ReliabilityWarning> initialWarnings;
  final int initialTabIndex;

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
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2).toInt(),
    )..addListener(_onTabChanged);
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
                      count: _currentWarnings.length),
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (_snapshot != null) ...[
            _buildScore(_snapshot!),
            const SizedBox(height: 12),
          ],
          if (_currentWarnings.isEmpty) ...[
            _buildEmptyWarnings(),
          ] else ...[
            for (final warning in _currentWarnings) ...[
              ReliabilityWarningCard(
                warning: warning,
                onContest: _contestIncident,
                onViewResidence: (id) => context.pushNamed(
                    ResidenceDetailsPageV2.name,
                    pathParameters: {'id': id}),
              ),
              const SizedBox(height: 8),
            ],
          ],
          if (_historyWarnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            _buildHistory(),
          ],
          if (_snapshot?.recoveryActions.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            _buildRecovery(_snapshot!),
          ],
        ],
      ),
    );
  }

  List<ReliabilityWarning> get _currentWarnings =>
      _warnings.where((warning) => warning.needsAttention).toList();

  List<ReliabilityWarning> get _historyWarnings => _warnings
      .where((warning) => !_currentWarnings.contains(warning))
      .toList();

  Widget _buildHistory() => Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: const Color(0xFFF7F8FA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Text('Historique · ${_historyWarnings.length}',
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          children: [
            for (final warning in _historyWarnings) ...[
              ReliabilityWarningCard(
                warning: warning,
                onContest: _contestIncident,
                onViewResidence: (id) => context.pushNamed(
                  ResidenceDetailsPageV2.name,
                  pathParameters: {'id': id},
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      );

  Widget _buildEmptyWarnings() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E8EC)),
      ),
      child: const Row(children: [
        Icon(Iconsax.shield_tick, color: Color(0xFF27835B)),
        SizedBox(width: 12),
        Expanded(
          child: Text('Tout est en règle',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Widget _buildRecovery(ProReliabilitySnapshot snapshot) => Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: const Color(0xFFF7F8FA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          title: const Text('Actions pour récupérer des points',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: Text('+${snapshot.pointsPerCycle} pts / cycle'),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            for (final action in snapshot.recoveryActions)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  action.done ? Iconsax.tick_circle : Iconsax.record_circle,
                  color: action.done ? AppColors.success : AppColors.primary,
                  size: 19,
                ),
                title: Text(action.label, style: const TextStyle(fontSize: 13)),
              ),
          ],
        ),
      );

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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE6E8EC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Expanded(
                  child: Text('Fiabilité',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: levelColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(snapshot.levelLabel,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: levelColor)),
                ),
              ]),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${snapshot.points}',
                    style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        height: 1)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4, left: 5),
                  child: Text('/$maxPoints pts',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500)),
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
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE9EDF3),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
