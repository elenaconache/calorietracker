import 'package:calorietracker/ui/widgets/text_field/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

class FoodFormRow extends StatelessWidget {
  final String firstLabel;
  final String secondLabel;
  final String? thirdLabel;
  final TextEditingController firstController;
  final TextEditingController secondController;
  final String? Function(String? text) firstValidation;
  final String? Function(String? text) secondValidation;
  final bool enabled;

  const FoodFormRow({
    super.key,
    required this.firstLabel,
    required this.secondLabel,
    this.thirdLabel,
    required this.firstController,
    required this.secondController,
    required this.firstValidation,
    required this.secondValidation,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppTextField(
            labelText: firstLabel,
            controller: firstController,
            inputType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            validate: firstValidation,
            maxLength: AppTextField.maxNumericInputLength,
            isDense: true,
            enabled: enabled,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppTextField(
            labelText: secondLabel,
            controller: secondController,
            inputType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            validate: secondValidation,
            maxLength: AppTextField.maxNumericInputLength,
            isDense: true,
            enabled: enabled,
          ),
        ),
      ],
    );
  }
}
