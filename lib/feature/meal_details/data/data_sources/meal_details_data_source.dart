import 'package:hive/hive.dart';
import 'package:reciepe_app/feature/meal_details/data/model/meal_details_model.dart';

abstract class MealDetailsLocalDataSource {
  Future<void> cacheMealDetails(MealDetailModel mealDetail);
  MealDetailModel? getMealDetails(String mealId);
}

class MealDetailsLocalDataSourceImp implements MealDetailsLocalDataSource {
  final Box _box = Hive.box('meal_details_box');

  @override
  Future<void> cacheMealDetails(MealDetailModel mealDetail) async {
    // نحفظ الـ raw map أو الموديل مباشرة
    await _box.put(mealDetail.idMeal, {
      'idMeal': mealDetail.idMeal,
      'strMeal': mealDetail.strMeal,
      'strCategory': mealDetail.strCategory,
      'strArea': mealDetail.strArea,
      'strInstructions': mealDetail.strInstructions,
      'strMealThumb': mealDetail.strMealThumb,
      'strTags': mealDetail.strTags,
      'strYoutube': mealDetail.strYoutube,
      'strSource': mealDetail.strSource,
      'ingredients': mealDetail.ingredients
          .map((e) => {'name': e.name, 'measure': e.measure})
          .toList(),
    });
  }

  @override
  MealDetailModel? getMealDetails(String mealId) {
    final rawData = _box.get(mealId);
    if (rawData != null) {
      final map = Map<String, dynamic>.from(rawData);
      
      // إعادة البناء اليدوية أو عبر FromJson لو عندك constructor مناسب
      List<IngredientModel> ingredients = [];
      if (map['ingredients'] != null) {
        ingredients = (map['ingredients'] as List).map((item) {
          final iMap = Map<String, dynamic>.from(item);
          return IngredientModel(name: iMap['name'], measure: iMap['measure']);
        }).toList();
      }

      return MealDetailModel(
        idMeal: map['idMeal'],
        strMeal: map['strMeal'],
        strCategory: map['strCategory'],
        strArea: map['strArea'],
        strInstructions: map['strInstructions'],
        strMealThumb: map['strMealThumb'],
        strTags: map['strTags'],
        strYoutube: map['strYoutube'],
        strSource: map['strSource'],
        ingredients: ingredients,
      );
    }
    return null;
  }
}