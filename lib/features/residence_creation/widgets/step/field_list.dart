import 'package:flutter/material.dart';
import 'package:immoplus_pro/app/design_system/design_system.dart';
import 'package:immoplus_pro/features/residence_creation/logic/residence_creation_cubit.dart';
import 'package:immoplus_pro/features/residence_creation/logic/residence_creation_state.dart';
import 'package:immoplus_pro/features/residence_creation/models/creation_flow.dart';
import 'package:immoplus_pro/features/residence_creation/widgets/fields/counters_field.dart';
import 'package:immoplus_pro/features/residence_creation/widgets/fields/dynamic_field.dart';

/// Construit les widgets d'une liste de champs visibles. Les champs
/// `counter` consécutifs sont regroupés dans une seule carte.
List<Widget> buildFieldWidgets({
  required List<CreationField> fields,
  required ResidenceCreationState state,
  required ResidenceCreationCubit cubit,
  List<CreationTip> tips = const [],
}) {
  final visible = fields.where((f) => f.isVisible(state.values)).toList();
  final widgets = <Widget>[];

  var i = 0;
  while (i < visible.length) {
    final field = visible[i];

    if (field.type == CreationFieldType.counter) {
      final group = <CreationField>[];
      while (
          i < visible.length && visible[i].type == CreationFieldType.counter) {
        group.add(visible[i]);
        i++;
      }
      widgets.add(CounterFieldsGroup(
        key: ValueKey('counters_${group.first.key}'),
        fields: group,
        values: state.values,
        errors: state.fieldErrors,
        onChanged: cubit.setValue,
      ));
      continue;
    }

    widgets.add(DynamicField(
      key: ValueKey(field.key),
      field: field,
      state: state,
      tips: tips,
    ));
    final rejectionHint = state.rejectionHints[field.key];
    if (rejectionHint != null) {
      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded,
                size: 18, color: AppColors.red600),
            AppSpacing.gap8,
            Expanded(
              child: Text(
                'À corriger : $rejectionHint',
                style: AppTypography.caption.copyWith(color: AppColors.red600),
              ),
            ),
          ],
        ),
      ));
    }
    i++;
  }
  return widgets;
}
