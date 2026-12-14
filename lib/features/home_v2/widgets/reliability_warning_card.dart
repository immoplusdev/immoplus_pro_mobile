import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/constantes/app_colors.dart';
import 'package:immoplus_pro/data/models/reliability/reliability_warning.dart';

class ReliabilityWarningCard extends StatefulWidget {
  const ReliabilityWarningCard({
    super.key,
    required this.warning,
    this.onViewResidence,
    this.onContest,
  });

  final ReliabilityWarning warning;
  final ValueChanged<String>? onViewResidence;
  final ValueChanged<String>? onContest;

  @override
  State<ReliabilityWarningCard> createState() => _ReliabilityWarningCardState();
}

class _ReliabilityWarningCardState extends State<ReliabilityWarningCard> {
  static const _ink = Color(0xFF182230);
  static const _muted = Color(0xFF667085);
  static const _line = Color(0xFFE7EAF0);
  bool _showDetails = false;

  ReliabilityWarning get warning => widget.warning;
  ValueChanged<String>? get onViewResidence => widget.onViewResidence;
  ValueChanged<String>? get onContest => widget.onContest;

  @override
  Widget build(BuildContext context) {
    final active = warning.needsAttention;
    final deduction = warning.pointsDeduction;
    final status = switch (warning.status) {
      'PENDING_VALIDATION' => 'En examen',
      'EXCLUDED' => 'Écarté',
      'CANCELLED' || 'ANNULLED' => 'Annulé',
      'RESOLVED' => 'Résolu',
      _ => 'À traiter',
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.current.warningLight
                      : AppColors.primaryLite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  warning.kind == ReliabilityWarningKind.incident
                      ? Iconsax.info_circle
                      : warning.kind == ReliabilityWarningKind.sanction
                          ? Iconsax.shield_security
                          : Iconsax.warning_2,
                  size: 18,
                  color: active ? AppColors.warningDark : AppColors.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(warning.title,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _ink)),
                    const SizedBox(height: 3),
                    Text(warning.residenceName,
                        style: const TextStyle(fontSize: 12, color: _muted)),
                  ],
                ),
              ),
              if (deduction > 0)
                Text('−$deduction pts',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error))
              else
                Text(status,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _muted)),
            ],
          ),
          const SizedBox(height: 14),
          Text(warning.reason,
              style: const TextStyle(fontSize: 14, height: 1.4, color: _ink)),
          TextButton.icon(
            onPressed: () => setState(() => _showDetails = !_showDetails),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(
              _showDetails ? Iconsax.arrow_up_2 : Iconsax.arrow_down_1,
              size: 15,
            ),
            label: Text(_showDetails ? 'Masquer les détails' : 'Détails'),
          ),
          if (_showDetails) ...[
            if (warning.resolutionAdvice?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 14),
              _detail('Comment agir', warning.resolutionAdvice!),
            ],
            if (warning.effect?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              _detail('Effet', warning.effect!),
            ],
            if (warning.pointsBefore != null &&
                warning.pointsAfter != null) ...[
              const SizedBox(height: 12),
              _detail('Score après cet avertissement',
                  '${warning.pointsBefore} → ${warning.pointsAfter} points'),
            ],
            if (warning.enforced &&
                warning.rankingMultiplier != null &&
                warning.rankingMultiplier! < 1) ...[
              const SizedBox(height: 12),
              _detail('Visibilité dans les recherches',
                  '${(warning.rankingMultiplier! * 100).round()} % de la visibilité habituelle'),
            ],
            if (warning.enforced && warning.hidden) ...[
              const SizedBox(height: 12),
              _detail('Visibilité', 'Résidence masquée des recherches'),
            ],
            if (warning.actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('ACTIONS À EFFECTUER',
                  style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w700,
                      color: _muted)),
              const SizedBox(height: 8),
              for (final action in warning.actions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            action.done
                                ? Iconsax.tick_circle
                                : Iconsax.record_circle,
                            size: 18,
                            color: action.done
                                ? AppColors.success
                                : AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(action.label,
                                style: const TextStyle(
                                    fontSize: 13, height: 1.4, color: _ink))),
                      ]),
                ),
            ],
            if (warning.contestStatus != null &&
                warning.contestStatus != 'NONE') ...[
              const SizedBox(height: 12),
              _detail(
                  'Contestation',
                  warning.contestStatus == 'PENDING'
                      ? 'En cours d’examen'
                      : warning.contestStatus == 'ACCEPTED'
                          ? 'Acceptée'
                          : 'Refusée'),
            ],
            if (warning.contestMessage?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              _detail('Votre contestation', warning.contestMessage!),
            ],
            if (warning.contestDecisionNote?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              _detail('Décision', warning.contestDecisionNote!),
            ],
            if (warning.exclusionReason?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              _detail('Motif d’exclusion', warning.exclusionReason!),
            ],
            if (warning.reviewAt != null ||
                warning.minEndsAt != null ||
                warning.occurredAt != null ||
                warning.startedAt != null ||
                warning.resolvedAt != null ||
                warning.contestedAt != null ||
                warning.contestDecidedAt != null ||
                warning.reservationId != null ||
                warning.scope != null ||
                warning.enforced) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (warning.occurredAt != null)
                    _meta('Le ${_date(warning.occurredAt!)}'),
                  if (warning.startedAt != null)
                    _meta('Depuis le ${_date(warning.startedAt!)}'),
                  if (warning.reviewAt != null)
                    _meta('Réexamen le ${_date(warning.reviewAt!)}'),
                  if (warning.minEndsAt != null)
                    _meta('Fin possible le ${_date(warning.minEndsAt!)}'),
                  if (warning.resolvedAt != null)
                    _meta('Résolu le ${_date(warning.resolvedAt!)}'),
                  if (warning.contestedAt != null)
                    _meta('Contesté le ${_date(warning.contestedAt!)}'),
                  if (warning.contestDecidedAt != null)
                    _meta('Décidé le ${_date(warning.contestDecidedAt!)}'),
                  if (warning.grave) _meta('Incident grave'),
                  if (warning.reservationId != null)
                    _meta('Réservation ${warning.reservationId}'),
                  if (warning.scope == 'ACCOUNT') _meta('Compte entier'),
                  if (warning.enforced) _meta('Mesure appliquée'),
                ],
              ),
            ],
            if (warning.canContest &&
                warning.sourceId != null &&
                onContest != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => onContest!(warning.sourceId!),
                icon: const Icon(Iconsax.message_question, size: 16),
                label: const Text('Contester cet incident'),
              ),
            ],
            if (warning.residenceId?.isNotEmpty == true &&
                onViewResidence != null) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => onViewResidence!(warning.residenceId!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Voir la résidence',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                    SizedBox(width: 5),
                    Icon(Iconsax.arrow_right_3,
                        size: 15, color: AppColors.primary),
                  ]),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _detail(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w700,
                  color: _muted)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(fontSize: 13, height: 1.45, color: _ink)),
        ],
      );

  Widget _meta(String value) =>
      Text(value, style: const TextStyle(fontSize: 11, color: _muted));

  String _date(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}
