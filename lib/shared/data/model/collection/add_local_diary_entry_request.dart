import 'package:calorietracker/shared/data/model/meal.dart';
import 'package:json_annotation/json_annotation.dart';

part 'add_local_diary_entry_request.g.dart';

@JsonSerializable()
class AddLocalDiaryEntryRequest {
  final int localId;
  final String entryDate;
  final String userId;
  final int foodUnitId;
  late final double servingQuantity;
  final Meal meal;
  final int foodId;

   AddLocalDiaryEntryRequest({
     required this.localId,
     required this.entryDate,
    required this.userId,
    required this.foodUnitId,
    required this.foodId,
    required double servingQuantity,
    required this.meal,
  }) {
    this.servingQuantity = formatServingQuantity(servingQuantity);
  }

  // Helper method to format serving quantity according to API constraints
  double formatServingQuantity(double quantity) {
    // Ensure at most 2 digits after decimal
    String formatted = quantity.toStringAsFixed(2);
    return double.parse(formatted);
  }

  factory AddLocalDiaryEntryRequest.fromJson(Map<String, dynamic> json) =>
      _$AddLocalDiaryEntryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AddLocalDiaryEntryRequestToJson(this);
}

List<Map<String, dynamic>> serializeAddLocalDiaryEntryRequestList(
  List<AddLocalDiaryEntryRequest> objects,
) => objects.map((e) => e.toJson()).toList();
