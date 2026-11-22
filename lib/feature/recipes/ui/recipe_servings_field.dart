import 'package:calorietracker/ui/app_strings.dart';
import 'package:calorietracker/ui/widgets/text_field/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

class RecipeServingsField extends StatelessWidget {
  final TextEditingController textController;
  final bool enabled;

  const RecipeServingsField({
    super.key,
    required this.textController,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      labelText: AppStrings.cookedQuantityGramsLabel,
      inputType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      maxLength: 6,
      autofocus: true,
      action: TextInputAction.done,
      controller: textController,
      hint: '100',
      enabled: enabled,
      textColor: enabled ? Theme.of(context).textTheme.bodyLarge?.color : null,
    );
  }
}
