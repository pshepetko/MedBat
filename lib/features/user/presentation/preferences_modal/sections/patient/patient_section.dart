import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/records/domain/entity/patient/patient.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/bloc/patient_bloc.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/utils/animated_reorderable_list.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/widgets/unified_patient_card.dart';
import 'package:medbat/gen/assets.gen.dart';

class PatientSection extends StatefulWidget {
  const PatientSection({super.key});

  @override
  State<PatientSection> createState() => _PatientSectionState();
}

class _PatientSectionState extends State<PatientSection> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    if (!_hasInitialized) {
      _hasInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final patientBloc = context.read<PatientBloc>();
        final currentSelectedPatientId = patientBloc.state.selectedPatientId;

        context.read<PatientBloc>().add(
          PatientPatientsLoaded(
            preserveOrder: true,
            preservePatientId: currentSelectedPatientId,
          ),
        );
      });
    }
  }

  void _handlePatientTap(String patientId) {
    final currentState = context.read<PatientBloc>().state;
    final isCurrentlyExpanded = currentState.expandedPatientIds.contains(
      patientId,
    );

    if (isCurrentlyExpanded) {
      return;
    }

    context.read<PatientBloc>().add(PatientReorder(patientId));
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = context.theme.dividerColor;
    final iconColor = context.colorScheme.onSurface.withValues(alpha: 0.6);
    final textColor = context.colorScheme.onSurface;

    return BlocBuilder<PatientBloc, PatientState>(
      builder: (context, state) {
        final patients = _orderedPatientsForDisplay(state);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.normal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(context, textColor, iconColor),
              const SizedBox(height: Insets.small),
              if (patients.isNotEmpty) ...[
                _buildPatientList(
                  context,
                  patients,
                  state,
                  borderColor,
                  iconColor,
                  textColor,
                ),
              ] else ...[
                _buildEmptyState(context, borderColor, iconColor, textColor),
              ],
              const SizedBox(height: Insets.small),
            ],
          ),
        );
      },
    );
  }

  List<Patient> _orderedPatientsForDisplay(PatientState state) {
    final patients = state.patients;
    if (patients.length < 2) return patients;

    bool contains(String? id) =>
        id != null && patients.any((patient) => patient.id == id);

    var activeId = state.selectedPatientId;
    if (!contains(activeId)) {
      for (final expandedId in state.expandedPatientIds) {
        if (contains(expandedId)) {
          activeId = expandedId;
          break;
        }
      }
    }

    final activeIndex = patients.indexWhere((patient) {
      return patient.id == activeId;
    });
    if (activeIndex <= 0) return patients;

    final ordered = List<Patient>.from(patients);
    final activePatient = ordered.removeAt(activeIndex);
    ordered.insert(0, activePatient);
    return ordered;
  }

  Widget _buildSectionHeader(
    BuildContext context,
    Color textColor,
    Color iconColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.l10n.patient,
          style: AppTextStyle.bodySmall.copyWith(color: textColor),
        ),
        const SizedBox(width: Insets.small),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Assets.icons.information.svg(
                width: 16,
                height: 16,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
              const SizedBox(width: Insets.extraSmall),
              Flexible(
                child: Text(
                  context.l10n.tapToSelectPatient,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppTextStyle.labelMedium.copyWith(color: iconColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPatientList(
    BuildContext context,
    List<Patient> patients,
    PatientState state,
    Color borderColor,
    Color iconColor,
    Color textColor,
  ) {
    return AnimatedReorderableList<Patient>(
      items: patients,
      itemIdExtractor: (patient) => patient.id,
      itemSpacing: Insets.small,
      itemBuilder: (context, patient, index, isBeingMoved) {
        final isAnimating = state.animatingPatientId == patient.id;
        final isCollapsing = state.collapsingPatientId == patient.id;
        final isExpanding = state.expandingPatientId == patient.id;

        return GestureDetector(
          key: ValueKey(patient.id),
          onTap: () {
            _handlePatientTap(patient.id);
          },
          child: UnifiedPatientCard(
            patient: patient,
            index: index,
            borderColor: borderColor,
            iconColor: iconColor,
            textColor: textColor,
            isCollapsing: isCollapsing,
            isExpanding: isExpanding,
            isAnimating: isAnimating,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    Color borderColor,
    Color iconColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(Insets.small),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Assets.icons.user.svg(
            width: 16,
            height: 16,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
          const SizedBox(width: Insets.small),
          Text(
            context.l10n.noPatientsFound,
            style: AppTextStyle.bodySmall.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
