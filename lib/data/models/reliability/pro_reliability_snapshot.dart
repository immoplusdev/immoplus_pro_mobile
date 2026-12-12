import 'package:immoplus_pro/data/models/reliability/reliability_warning.dart';

class ProReliabilitySnapshot {
  const ProReliabilitySnapshot({
    required this.active,
    required this.enforced,
    required this.points,
    required this.maxPoints,
    required this.level,
    required this.levelLabel,
    required this.warnings,
    required this.pointsPerCycle,
    required this.recoveryActions,
  });

  final bool active;
  final bool enforced;
  final int points;
  final int maxPoints;
  final int level;
  final String levelLabel;
  final List<ReliabilityWarning> warnings;
  final int pointsPerCycle;
  final List<ReliabilityAction> recoveryActions;

  List<ReliabilityWarning> get currentWarnings => warnings.where((warning) {
        if (!warning.needsAttention) return false;
        return warning.kind == ReliabilityWarningKind.manual ||
            (active && enforced);
      }).toList();

  factory ProReliabilitySnapshot.fromJson(Map<String, dynamic> view) {
    final warnings = <ReliabilityWarning>[];
    for (final item in (view['manualWarnings'] as List? ?? const [])) {
      if (item is Map) {
        final warning =
            ReliabilityWarning.fromManual(Map<String, dynamic>.from(item));
        if (warning != null) warnings.add(warning);
      }
    }
    for (final item in (view['sanctions'] as List? ?? const [])) {
      if (item is Map) {
        final warning = ReliabilityWarning.fromSanction(
          Map<String, dynamic>.from(item),
        );
        if (warning != null) warnings.add(warning);
      }
    }
    for (final item in (view['incidents'] as List? ?? const [])) {
      if (item is Map) {
        final warning =
            ReliabilityWarning.fromIncident(Map<String, dynamic>.from(item));
        if (warning != null) warnings.add(warning);
      }
    }
    warnings.sort((a, b) {
      final attention =
          (b.needsAttention ? 1 : 0).compareTo(a.needsAttention ? 1 : 0);
      if (attention != 0) return attention;
      return (b.occurredAt ?? b.startedAt ?? DateTime(1970))
          .compareTo(a.occurredAt ?? a.startedAt ?? DateTime(1970));
    });
    final recovery = view['recovery'] is Map
        ? Map<String, dynamic>.from(view['recovery'])
        : const <String, dynamic>{};
    return ProReliabilitySnapshot(
      active: view['active'] == true,
      enforced: view['enforced'] == true,
      points: (view['points'] as num?)?.toInt() ?? 0,
      maxPoints: (view['maxPoints'] as num?)?.toInt() ?? 100,
      level: (view['level'] as num?)?.toInt() ?? 0,
      levelLabel: view['levelLabel']?.toString() ?? '',
      warnings: warnings,
      pointsPerCycle: (recovery['pointsPerCycle'] as num?)?.toInt() ?? 0,
      recoveryActions: ReliabilityAction.fromList(recovery['actions']),
    );
  }
}
