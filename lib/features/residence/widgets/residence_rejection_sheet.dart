import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:immoplus_pro/data/models/residence/residence_rejection_notice.dart';

class ResidenceRejectionSheet extends StatelessWidget {
  const ResidenceRejectionSheet({
    super.key,
    required this.notice,
    required this.onClose,
  });

  final ResidenceRejectionNotice notice;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, bottomPadding > 0 ? bottomPadding + 16 : 28),
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.78),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, -4),
            )
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFFEECEB),
                  child: Icon(Icons.error_outline,
                      color: Color(0xFFB42318), size: 32),
                ),
              ),
              const Gap(16),
              const Text('Résidence rejetée',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF001B3D))),
              const Gap(8),
              Text(notice.residenceName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const Gap(20),
              const Text('Motifs de rejet',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const Gap(8),
              if (notice.reasons.isEmpty)
                const Text(
                    'Les motifs détaillés ne sont pas disponibles pour ce rejet.'),
              for (final reason in notice.reasons)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.close,
                          size: 17, color: Color(0xFFB42318)),
                      const Gap(9),
                      Expanded(child: Text(reason)),
                    ],
                  ),
                ),
              if (notice.comment != null &&
                  notice.comment!.trim().isNotEmpty) ...[
                const Gap(14),
                const Text('Précision de l’équipe',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const Gap(6),
                Text(notice.comment!),
              ],
              const Gap(22),
              FilledButton(onPressed: onClose, child: const Text('Fermer')),
            ],
          ),
        ),
      ),
    );
  }
}
