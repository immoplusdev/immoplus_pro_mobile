import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/data/models/dashboard/pro_performance.dart';
import 'package:immoplus_pro/data/repositories/pro_performance_repository.dart';

const _ink = Color(0xFF07020D);
const _brand = Color(0xFF2744DE);
const _surfaces = [
  Color(0xFF0D9488), // Turquoise — fiabilité
  Color(0xFF8B5CF6), // Violet vif — certification
  Color(0xFFE06C0A), // Orange mandarine — gains potentiels
];
String _number(num value) => NumberFormat('#,##0.#', 'fr_FR').format(value);

class ProPerformanceBento extends StatefulWidget {
  const ProPerformanceBento({
    super.key,
    required this.onReliability,
    required this.onCertification,
    required this.onRequests,
    this.repository,
  });

  final VoidCallback onReliability, onCertification, onRequests;
  final ProPerformanceRepository? repository;

  @override
  State<ProPerformanceBento> createState() => _ProPerformanceBentoState();
}

class _ProPerformanceBentoState extends State<ProPerformanceBento>
    with WidgetsBindingObserver {
  late final ProPerformanceRepository _repository;
  ProPerformance? _data;
  int _generation = 0;
  int _periodDays = 30;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProPerformanceRepository();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load({int? days}) async {
    final requestedDays = days ?? _periodDays;
    if (requestedDays != _periodDays) {
      setState(() => _periodDays = requestedDays);
    }
    final generation = ++_generation;
    setState(() {
      _loading = _data == null;
      _failed = false;
    });
    try {
      final data = await _repository.fetch(days: requestedDays);
      if (!mounted || generation != _generation) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mes objectifs',
            style: TextStyle(
              color: _ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 8),
          if (_failed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: const Color(0xFFF5F2EC),
                  borderRadius: BorderRadius.circular(22)),
              child: Column(children: [
                const Text('Impossible de charger vos objectifs.'),
                TextButton.icon(
                    onPressed: _load,
                    icon: const Icon(Iconsax.refresh),
                    label: const Text('Réessayer')),
              ]),
            )
          else if (_loading)
            Semantics(
                label: 'Chargement des objectifs',
                child: _grid([
                  for (var index = 0; index < 4; index++)
                    Container(
                      height: index == 3
                          ? 72
                          : index == 2
                              ? 88
                              : 116,
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FB),
                          borderRadius: BorderRadius.circular(20)),
                      child: Center(
                        child: SizedBox(
                          width: 40,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _brand,
                          ),
                        ),
                      ),
                    ),
                ]))
          else if (_data != null) ...[
            _cards(_data!),
          ],
        ],
      ),
    );
  }

  Widget _grid(List<Widget> cards) =>
      LayoutBuilder(builder: (context, constraints) {
        final single = constraints.maxWidth < 290 ||
            MediaQuery.textScalerOf(context).scale(14) > 21;
        if (single) {
          return Column(children: [
            for (final card in cards)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
          ]);
        }
        if (cards.length == 3 || cards.length == 4) {
          return Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 9),
                    Expanded(child: cards[1]),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              if (cards.length == 3)
                cards[2]
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: cards[2]),
                      const SizedBox(width: 9),
                      Expanded(flex: 2, child: cards[3]),
                    ],
                  ),
                ),
            ],
          );
        }
        return Column(children: [
          for (var i = 0; i < cards.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 9),
            IntrinsicHeight(
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: 9),
                  Expanded(child: cards[i + 1]),
                ])),
          ],
        ]);
      });

  Widget _cards(ProPerformance data) {
    final r = data.reliability;
    final c = data.certification;
    final g = data.gains;
    return _grid([
      _PerformanceCard(
        title: 'Fiabilité',
        icon: Iconsax.shield_tick,
        color: _surfaces[0],
        foreground: Colors.white,
        value: _number(r.points),
        unit: '/${_number(r.maxPoints)}',
        subtitle: r.level == 0 ? 'Sans sanction' : r.levelLabel,
        evolution: data.reliabilityEvolution,
        onTap: widget.onReliability,
      ),
      _PerformanceCard(
        title: 'Certification',
        icon: Iconsax.verify,
        color: _surfaces[1],
        foreground: Colors.white,
        value: _number(c.score),
        unit: '/${_number(c.maxScore)}',
        subtitle: switch (c.status) {
          'certifie' => 'Certifié',
          'eligible' => 'Éligible',
          'suspendu' => 'Suspendu',
          'retire' => 'Retiré',
          _ => 'En progression',
        },
        evolution: c.evolution,
        onTap: widget.onCertification,
      ),
      _PerformanceCard(
        title: 'Réservations',
        icon: Iconsax.tick_circle,
        color: _brand,
        foreground: Colors.white,
        value: data.requests.acceptanceRate != null
            ? _number(data.requests.acceptanceRate!)
            : '—',
        unit: data.requests.acceptanceRate == null ? '' : '%',
        subtitle: data.requests.acceptanceRate == null
            ? 'Aucune demande évaluée'
            : '${data.requests.accepted}/${data.requests.eligible} acceptées',
        evolution: data.requests.evolution,
        compact: true,
        onTap: widget.onRequests,
      ),
      _PerformanceCard(
        title: 'Gains potentiels',
        icon: Iconsax.wallet_3,
        color: _surfaces[2],
        foreground: Colors.white,
        value: _number(g.goalAmount),
        unit: ' F CFA',
        evolution: g.evolution,
        money: true,
        subtitle: '${g.goalAccepted}/${g.goalTarget} demandes',
        wide: true,
        selectedDays: _periodDays,
        onPeriodChanged: (days) => _load(days: days),
        onTap: () => _showGains(g),
      ),
    ]);
  }

  void _showGains(GainsPerformance gains) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            22, 12, 22, 20 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8D5D0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _surfaces[2].withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Iconsax.wallet_3,
                      color: Color(0xFFE06C0A), size: 21),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Gains potentiels',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.pop(sheetContext),
                  icon: const Icon(Iconsax.close_circle, size: 21),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _surfaces[2],
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ESTIMATION DE REVENUS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_number(gains.goalAmount)} F CFA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${gains.goalAccepted}/${gains.goalTarget} demandes acceptées',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Montant possible si vous acceptez les demandes et gardez votre calendrier à jour.',
              style: const TextStyle(color: _ink, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              'Sur ${gains.forecastDays ?? 30} jours : ${gains.requestsToAccept} demandes à accepter sur ${gains.eligibleRequests}.',
              style: const TextStyle(
                  color: Color(0xFF625D56), fontSize: 12, height: 1.35),
            ),
            if (gains.residences.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Par résidence',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final residence in gains.residences)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    const Icon(Iconsax.building,
                        size: 19, color: Color(0xFFE06C0A)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(residence.name,
                            style: const TextStyle(
                                color: _ink, fontWeight: FontWeight.w600)),
                        Text(
                            residence.eligibleRequests == null
                                ? '${residence.requestsToAccept} demandes acceptables'
                                : '${residence.requestsToAccept} sur ${residence.eligibleRequests} demandes acceptables',
                            style: const TextStyle(fontSize: 12, color: _ink)),
                      ],
                    )),
                    const SizedBox(width: 8),
                    Flexible(
                        child: Text('${_number(residence.amount)} F CFA',
                            style: const TextStyle(
                                color: _ink, fontWeight: FontWeight.w700))),
                  ]),
                ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _brand,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  widget.onRequests();
                },
                icon: const Icon(Iconsax.arrow_right_3, size: 18),
                label: const Text('Voir les demandes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerformanceCard extends StatelessWidget {
  const _PerformanceCard(
      {required this.title,
      required this.icon,
      required this.color,
      required this.foreground,
      required this.value,
      required this.unit,
      required this.subtitle,
      required this.evolution,
      required this.onTap,
      this.money = false,
      this.wide = false,
      this.compact = false,
      this.selectedDays = 30,
      this.onPeriodChanged});

  final String title, value, unit, subtitle;
  final IconData icon;
  final Color color, foreground;
  final PerformanceEvolution evolution;
  final VoidCallback onTap;
  final int selectedDays;
  final ValueChanged<int>? onPeriodChanged;
  final bool money, wide, compact;

  @override
  Widget build(BuildContext context) => ColorBento(
        color: color,
        child: Material(
          color: Colors.transparent,
          child: wide
              ? Stack(
                  children: [
                    InkWell(
                      onTap: onTap,
                      child: _wideContent(),
                    ),
                  ],
                )
              : InkWell(
                  onTap: onTap,
                  child: DefaultTextStyle(
                    style: TextStyle(
                        color: foreground, fontSize: 10, height: 1.15),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _PerformanceIcon(
                                  icon: icon,
                                  color: Colors.white,
                                  background:
                                      Colors.white.withValues(alpha: .18),
                                  size: compact ? 23 : 27,
                                ),
                                SizedBox(width: compact ? 6 : 8),
                                Expanded(
                                    child: Text(title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: foreground,
                                            fontSize: compact ? 11 : 13,
                                            fontWeight: FontWeight.w700))),
                              ]),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text.rich(
                                TextSpan(text: value, children: [
                                  TextSpan(
                                      text: unit,
                                      style: TextStyle(
                                          fontSize: money ? 11 : 17,
                                          fontWeight: FontWeight.w500)),
                                ]),
                                style: const TextStyle(
                                    fontSize: 23,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ])),
                          ),
                          if (evolution.canDisplay) ...[
                            const SizedBox(height: 3),
                            _EvolutionBadge(evolution: evolution, money: money),
                          ],
                          const SizedBox(height: 3),
                          Text(subtitle),
                        ]),
                  ),
                ),
        ),
      );

  Widget _wideContent() => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _PerformanceIcon(
                icon: icon,
                color: Colors.white,
                background: Colors.white.withValues(alpha: .18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      text: value,
                      children: [
                        TextSpan(
                          text: unit,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      color: foreground,
                      fontSize: 27,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.7,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    subtitle,
                    maxLines: 1,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (onPeriodChanged != null) ...[
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PeriodChip(
                          days: 7,
                          selected: selectedDays == 7,
                          onTap: () => onPeriodChanged!(7),
                        ),
                        const SizedBox(width: 4),
                        _PeriodChip(
                          days: 30,
                          selected: selectedDays == 30,
                          onTap: () => onPeriodChanged!(30),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      );
}

class ColorBento extends StatelessWidget {
  const ColorBento({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    Color tint(double amount) => Color.lerp(color, Colors.white, amount)!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint(.12), color],
        ),
        borderRadius: radius,
        border: Border.all(color: tint(.30)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                const Positioned(
                  right: -28,
                  top: -28,
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: Color(0x14FFFFFF),
                  ),
                ),
                Padding(padding: const EdgeInsets.all(9), child: child),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip(
      {required this.days, required this.selected, required this.onTap});

  final int days;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: selected ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color:
                selected ? Colors.white : Colors.white.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${days}j',
            style: TextStyle(
              color: selected ? _surfaces[2] : Colors.white,
              fontSize: 9,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      );
}

class _PerformanceIcon extends StatelessWidget {
  const _PerformanceIcon({
    required this.icon,
    required this.color,
    required this.background,
    this.size = 27,
  });

  final IconData icon;
  final Color color, background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: size * .59, color: color),
      );
}

class _EvolutionBadge extends StatelessWidget {
  const _EvolutionBadge({required this.evolution, required this.money});
  final PerformanceEvolution evolution;
  final bool money;

  @override
  Widget build(BuildContext context) {
    final down = evolution.direction == 'down';
    final stable = evolution.direction == 'stable';
    final foreground = down
        ? const Color(0xFFB42318)
        : stable
            ? const Color(0xFF71717A)
            : const Color(0xFF16803C);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
            stable
                ? Iconsax.minus
                : down
                    ? Iconsax.trend_down
                    : Iconsax.trend_up,
            size: 12,
            color: foreground),
        const SizedBox(width: 3),
        Text(
            '${evolution.delta! > 0 ? '+' : ''}${_number(evolution.delta!)} ${money ? 'F CFA' : 'pts'}',
            style: TextStyle(
                fontSize: 9, fontWeight: FontWeight.w500, color: foreground)),
      ],
    );
  }
}
