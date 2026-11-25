import 'dart:async';

import 'package:calorietracker/feature/diary/logic/diary_bloc.dart';
import 'package:calorietracker/shared/data/helper/async_state.dart';
import 'package:calorietracker/shared/data/model/local/local_ingredient.dart';
import 'package:calorietracker/shared/data/model/nutrition.dart';
import 'package:calorietracker/shared/data/service/numeric_formatting_service.dart';
import 'package:calorietracker/shared/di/dependency_injection.dart';
import 'package:calorietracker/feature/add_food/data/add_food_arguments.dart';
import 'package:calorietracker/feature/add_food/logic/add_food_cubit.dart';
import 'package:calorietracker/feature/add_food/data/food_log.dart';
import 'package:calorietracker/ui/widgets/calories_macros_section.dart';
import 'package:calorietracker/ui/widgets/nutrition_section.dart';
import 'package:calorietracker/shared/data/model/meal.dart';
import 'package:calorietracker/shared/data/service/logging_service.dart';
import 'package:calorietracker/ui/app_strings.dart';
import 'package:calorietracker/ui/widgets/app_divider.dart';
import 'package:calorietracker/ui/widgets/text_field/app_text_field.dart';
import 'package:calorietracker/ui/widgets/dropdown/app_dropdown_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddFoodView extends StatelessWidget {
  final AddFoodArguments args;

  const AddFoodView({super.key, required this.args});

  bool get _isAddIngredientView => args.meal == null;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AddFoodCubit>(
      create: (_) {
        final cubit = getIt<AddFoodCubit>()
          ..selectMeal(meal: args.meal)
          ..initializeNutrients(nutrition: args.food.nutrition);
        if ((args.servingSize ?? 100) != 100) {
          cubit.recalculateNutrition(
            servingSizeGrams: args.servingSize.toString(),
          );
        }
        return cubit;
      },
      child: BlocConsumer<AddFoodCubit, AddFoodState>(
        listener: (context, state) {
          state.addFoodResult.status.maybeWhen(
            failure: () {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      args.diaryEntryId != null ||
                              args.localDiaryEntryId != null
                          ? AppStrings.updateLogError
                          : AppStrings.errorAddFood,
                    ),
                  ),
                );
              } else {
                getIt<LoggingService>().info(
                  'Could not show error snack bar. Context unmounted.',
                );
              }
            },
            success: () {
              if (context.mounted) {
                if (_isAddIngredientView) {
                  final localIngredient =
                      state.addFoodResult.data as LocalIngredient;
                  Navigator.of(context).pop(localIngredient);
                } else {
                  Navigator.pop(context);
                  final message = AppStrings.foodLoggedMessage;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(message)));
                }
              } else {
                getIt<LoggingService>().info(
                  'Could not pop add food screen. Context unmounted.',
                );
              }
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                _isAddIngredientView
                    ? AppStrings.addIngredientTitle
                    : AppStrings.logFoodLabel,
              ),
              actions: [
                state.addFoodResult.status is LoadingStatus
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : IconButton(
                        // TODO: send barcode as parameter to this view if the user scanned a barcode.
                        onPressed: () =>
                            _confirmFood(context, state.servingSize ?? 100),
                        icon: const Icon(Icons.check, size: 32),
                      ),
              ],
            ),
            body: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
                  child: Text(
                    args.food.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (args.food.brandName != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16),
                    child: Text(
                      args.food.brandName!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                const SizedBox(height: 12),
                const AppDivider(),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppTextField(
                    initialValue: getIt<NumericFormattingService>().formatServingQuantity(args.servingSize),
                    enabled: state.addFoodResult.status is! LoadingStatus,
                    labelText: AppStrings.servingsLabel,
                    suffixIcon: Icons.clear,
                    onSuffixIconPressed: () =>
                        _onServingSizeChanged(context, ''),
                    onChanged: (value) => _onServingSizeChanged(context, value),
                    inputType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    maxLength: 6,
                    autofocus: true,
                    action: TextInputAction.done,
                    hint: '100',
                  ),
                ),
                if (args.meal != null) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppDropdownButton<Meal>(
                      hint: AppStrings.mealLabel,
                      onChanged: (selectedMeal) => context
                          .read<AddFoodCubit>()
                          .selectMeal(meal: selectedMeal),
                      optionNameMapper: (meal) => meal.label,
                      options: Meal.values,
                      selectedOption: state.selectedMeal,
                      enabled: state.addFoodResult.status is! LoadingStatus,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                const AppDivider(),
                CaloriesMacrosSection(
                  nutrition: Nutrition.perServing(
                    nutritionPer100Grams: state.nutrition,
                    servingSizeGrams: state.servingSize ?? 100,
                  ),
                ),
                const SizedBox(height: 12),
                const AppDivider(),
                NutritionSection(
                  nutrition: Nutrition.perServing(
                    nutritionPer100Grams: state.nutrition,
                    servingSizeGrams: state.servingSize ?? 100,
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmFood(BuildContext context, double? servingQuantity) {
    if (servingQuantity == null) {
      getIt<LoggingService>().handle(
        Exception('Could not log food with null serving quantity.'),
        StackTrace.current,
      );
    } else {
      if (_isAddIngredientView) {
        _confirmRecipeIngredient(context, servingQuantity);
      } else {
        final date = context.read<DiaryBloc>().state.selectedDay;
        _confirmDiaryLog(servingQuantity, date, context);
      }
    }
  }

  void _confirmDiaryLog(
    double servingQuantity,
    DateTime date,
    BuildContext context,
  ) {
    final cubit = context.read<AddFoodCubit>();
    final foodLog = FoodLog(
      meal: cubit.state.selectedMeal ?? args.meal!,
      food: args.food,
      servingQuantity: servingQuantity,
      localFoodId: args.localFoodId,
      date: date,
    );
    unawaited(
      cubit.logFood(
        foodLog: foodLog,
        remoteDiaryEntryId: args.diaryEntryId,
        localDiaryEntryId: args.localDiaryEntryId,
        initialMeal: args.meal,
      ),
    );
  }

  void _confirmRecipeIngredient(BuildContext context, double servingQuantity) {
    context.read<AddFoodCubit>().createFood(
      food: args.food,
      servingSize: servingQuantity,
    );
  }

  void _onServingSizeChanged(BuildContext context, String? value) {
    context.read<AddFoodCubit>().recalculateNutrition(
      servingSizeGrams: value ?? '',
    );
  }
}