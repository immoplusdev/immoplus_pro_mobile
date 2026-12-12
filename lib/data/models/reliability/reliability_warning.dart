class ReliabilityWarning {
  const ReliabilityWarning({
    required this.key,
    this.sourceId,
    required this.title,
    required this.reason,
    required this.residenceName,
    this.effect,
    this.residenceId,
    this.reviewAt,
    this.level = 0,
    this.kind = ReliabilityWarningKind.manual,
    this.status = 'ACTIVE',
    this.pointsDeduction = 0,
    this.pointsBefore,
    this.pointsAfter,
    this.resolutionAdvice,
    this.occurredAt,
    this.reservationId,
    this.exclusionReason,
    this.contestStatus,
    this.contestDecisionNote,
    this.contestMessage,
    this.contestedAt,
    this.contestDecidedAt,
    this.resolvedAt,
    this.grave = false,
    this.canContest = false,
    this.scope,
    this.rankingMultiplier,
    this.hidden = false,
    this.enforced = false,
    this.startedAt,
    this.minEndsAt,
    this.actions = const [],
  });

  final String key;
  final String? sourceId;
  final String title;
  final String reason;
  final String residenceName;
  final String? effect;
  final String? residenceId;
  final DateTime? reviewAt;
  final int level;
  final ReliabilityWarningKind kind;
  final String status;
  final int pointsDeduction;
  final int? pointsBefore;
  final int? pointsAfter;
  final String? resolutionAdvice;
  final DateTime? occurredAt;
  final String? reservationId;
  final String? exclusionReason;
  final String? contestStatus;
  final String? contestDecisionNote;
  final String? contestMessage;
  final DateTime? contestedAt;
  final DateTime? contestDecidedAt;
  final DateTime? resolvedAt;
  final bool grave;
  final bool canContest;
  final String? scope;
  final double? rankingMultiplier;
  final bool hidden;
  final bool enforced;
  final DateTime? startedAt;
  final DateTime? minEndsAt;
  final List<ReliabilityAction> actions;

  bool get needsAttention =>
      status == 'ACTIVE' || status == 'PENDING_VALIDATION';

  static ReliabilityWarning? fromManual(Map<String, dynamic> data) {
    final id = data['id']?.toString();
    if (id == null || id.isEmpty || data['status'] != 'ACTIVE') return null;
    final reason = data['reason']?.toString().trim();
    if (reason == null || reason.isEmpty) return null;
    final residenceId = data['residenceId']?.toString();
    final residenceName = data['residenceName']?.toString().trim();
    return ReliabilityWarning(
      key: 'manual:$id',
      title: 'Avertissement',
      reason: reason,
      residenceName: residenceId == null
          ? 'Votre compte professionnel'
          : (residenceName == null || residenceName.isEmpty
              ? 'Votre résidence'
              : residenceName),
      residenceId: residenceId,
      level: 1,
      kind: ReliabilityWarningKind.manual,
      pointsDeduction: (data['pointsDeduction'] as num?)?.toInt() ?? 0,
      pointsBefore: (data['pointsBefore'] as num?)?.toInt(),
      pointsAfter: (data['pointsAfter'] as num?)?.toInt(),
      resolutionAdvice: data['resolutionAdvice']?.toString(),
      occurredAt: DateTime.tryParse(data['createdAt']?.toString() ?? ''),
    );
  }

  static ReliabilityWarning? fromSanction(Map<String, dynamic> data) {
    final id = data['id']?.toString();
    final status = data['status']?.toString();
    if (id == null ||
        id.isEmpty ||
        (status != 'ACTIVE' && status != 'PENDING_VALIDATION')) {
      return null;
    }

    final level = (data['level'] as num?)?.toInt() ?? 0;
    final pending = status == 'PENDING_VALIDATION';
    final title = pending
        ? 'Mesure en cours d’examen'
        : switch (level) {
            1 => 'Avertissement',
            2 => 'Visibilité réduite',
            3 => 'Résidence masquée des recherches',
            4 => 'Résidences masquées des recherches',
            _ => 'Avertissement',
          };
    final reason = data['reason']?.toString().trim();
    final effect = data['effect']?.toString().trim();
    final scope = data['scope']?.toString();
    final residenceId = data['residenceId']?.toString();
    return ReliabilityWarning(
      key: 'sanction:$id:$status',
      title: title,
      reason: reason == null || reason.isEmpty
          ? 'Une mesure concerne votre activité professionnelle.'
          : reason,
      residenceName: scope == 'ACCOUNT'
          ? 'Toutes vos résidences'
          : (data['residenceName']?.toString().trim().isNotEmpty == true
              ? data['residenceName'].toString()
              : 'Votre résidence'),
      effect: effect != null && effect.isNotEmpty ? effect : null,
      residenceId: scope == 'RESIDENCE' ? residenceId : null,
      reviewAt: DateTime.tryParse(data['reviewAt']?.toString() ?? ''),
      level: level,
      kind: ReliabilityWarningKind.sanction,
      status: status!,
      scope: scope,
      rankingMultiplier: (data['rankingMultiplier'] as num?)?.toDouble(),
      hidden: data['hidden'] == true,
      enforced: data['enforced'] == true,
      startedAt: DateTime.tryParse(data['startedAt']?.toString() ?? ''),
      minEndsAt: DateTime.tryParse(data['minEndsAt']?.toString() ?? ''),
      actions: ReliabilityAction.fromList(data['actions']),
    );
  }

  static ReliabilityWarning? fromIncident(Map<String, dynamic> data) {
    final id = data['id']?.toString();
    if (id == null || id.isEmpty) return null;
    final status = data['status']?.toString() ?? 'ACTIVE';
    final type = data['type']?.toString();
    final title = switch (type) {
      'DEMANDE_EXPIREE' => 'Demande sans réponse',
      'ANNULATION_APRES_ACCEPTATION' => 'Réservation annulée',
      _ => 'Incident à vérifier',
    };
    final residenceId = data['residenceId']?.toString();
    return ReliabilityWarning(
      key:
          'incident:$id:$status:${(data['contest'] as Map?)?['status'] ?? 'NONE'}',
      sourceId: id,
      title: title,
      reason: switch (type) {
        'DEMANDE_EXPIREE' => 'Une demande a expiré sans réponse.',
        'ANNULATION_APRES_ACCEPTATION' =>
          'Une réservation a été annulée après acceptation.',
        _ => 'Un incident a été relevé pour votre activité.',
      },
      residenceName: data['residenceName']?.toString().trim().isNotEmpty == true
          ? data['residenceName'].toString()
          : 'Votre résidence',
      residenceId: residenceId,
      kind: ReliabilityWarningKind.incident,
      status: status,
      pointsDeduction:
          status == 'ACTIVE' ? (data['points'] as num?)?.toInt() ?? 0 : 0,
      occurredAt: DateTime.tryParse(data['occurredAt']?.toString() ?? ''),
      reservationId: data['reservationId']?.toString(),
      exclusionReason: data['exclusionReason']?.toString(),
      grave: data['grave'] == true,
      resolvedAt: DateTime.tryParse(data['resolvedAt']?.toString() ?? ''),
      contestStatus: (data['contest'] as Map?)?['status']?.toString(),
      contestDecisionNote:
          (data['contest'] as Map?)?['decisionNote']?.toString(),
      contestMessage: (data['contest'] as Map?)?['message']?.toString(),
      contestedAt: DateTime.tryParse(
          (data['contest'] as Map?)?['contestedAt']?.toString() ?? ''),
      contestDecidedAt: DateTime.tryParse(
          (data['contest'] as Map?)?['decidedAt']?.toString() ?? ''),
      canContest: (data['contest'] as Map?)?['canContest'] == true,
    );
  }
}

enum ReliabilityWarningKind { manual, incident, sanction }

class ReliabilityAction {
  const ReliabilityAction(
      {required this.code, required this.label, required this.done});

  final String code;
  final String label;
  final bool done;

  static List<ReliabilityAction> fromList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => ReliabilityAction(
              code: item['code']?.toString() ?? '',
              label: item['label']?.toString() ?? '',
              done: item['done'] == true,
            ))
        .toList();
  }
}
