import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:immoplus_pro/constantes/app_colors.dart';
import 'package:immoplus_pro/data/models/reliability/reliability_warning.dart';
import 'package:immoplus_pro/features/home_v2/widgets/reliability_warning_card.dart';

class ReliabilityWarningsSheet extends StatelessWidget {
  const ReliabilityWarningsSheet({
    super.key,
    required this.warnings,
    required this.onClose,
    required this.onViewResidence,
  });

  final List<ReliabilityWarning> warnings;
  final VoidCallback onClose;
  final ValueChanged<String> onViewResidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.78),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD0D5DD),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Iconsax.warning_2,
                      size: 24, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Avertissements',
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF182230))),
                ),
              ]),
              const SizedBox(height: 12),
              const Text(
                'Des éléments de votre activité demandent votre attention.',
                style: TextStyle(fontSize: 13, color: Color(0xFF667085)),
              ),
              const SizedBox(height: 20),
              for (final warning in warnings) ...[
                ReliabilityWarningCard(
                    warning: warning, onViewResidence: onViewResidence),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onClose,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF667085),
                    backgroundColor: const Color(0xFFF8F9FB),
                    side: const BorderSide(color: Color(0xFFD0D5DD)),
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Fermer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
