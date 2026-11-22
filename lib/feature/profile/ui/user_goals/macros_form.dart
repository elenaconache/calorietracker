import 'package:calorietracker/shared/di/dependency_injection.dart';
import 'package:calorietracker/ui/app_strings.dart';
import 'package:calorietracker/ui/widgets/text_field/app_text_field.dart';
import 'package:calorietracker/shared/data/validators/food_validator.dart';
import 'package:material_ui/material_ui.dart';

class MacrosForm extends StatelessWidget {
  final TextEditingController carbsController;
  final TextEditingController proteinController;
  final TextEditingController fatController;
  final bool enabled;

  const MacrosForm({
    super.key,
    required this.carbsController,
    required this.proteinController,
    required this.fatController,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final foodValidator = getIt<FoodValidator>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 30),
        AppTextField(
          validate: foodValidator.validateMacro,
          controller: carbsController,
          maxLength: 4,
          labelText: AppStrings.carbsLabel,
          inputType: TextInputType.numberWithOptions(signed: true),
          action: TextInputAction.next,
          enabled: enabled,
        ),
        const SizedBox(height: 8),
        AppTextField(
          validate: foodValidator.validateMacro,
          controller: proteinController,
          maxLength: 4,
          labelText: AppStrings.proteinLabel,
          inputType: TextInputType.numberWithOptions(signed: true),
          action: TextInputAction.next,
          enabled: enabled,
        ),
        const SizedBox(height: 8),
        AppTextField(
          validate: foodValidator.validateMacro,
          controller: fatController,
          maxLength: 4,
          labelText: AppStrings.fatLabel,
          inputType: TextInputType.numberWithOptions(signed: true),
          action: TextInputAction.next,
          enabled: enabled,
        ),
      ],
    );
  }
}
