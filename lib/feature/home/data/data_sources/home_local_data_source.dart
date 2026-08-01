import 'package:hive/hive.dart';
import 'package:reciepe_app/feature/home/data/model/category_model.dart';
import 'package:reciepe_app/feature/home/data/model/meal_model.dart';

abstract class HomeLocalDataSource {
  Future<void> cacheCategories(List<CategoryModel> categories);
  List<CategoryModel>? getCategories();
  
  Future<void> cacheMeals(String category, List<MealModel> meals);
  List<MealModel>? getMealsByCategory(String category);
}

class HomeLocalDataSourceImp implements HomeLocalDataSource {
  final Box _categoriesBox = Hive.box('categories_box');
  final Box _mealsBox = Hive.box('meals_box');

  @override
  Future<void> cacheCategories(List<CategoryModel> categories) async {
    final rawData = categories.map((e) => e.toJson()).toList();
    await _categoriesBox.put('cached_categories', rawData);
  }

  @override
  List<CategoryModel>? getCategories() {
    final rawData = _categoriesBox.get('cached_categories');
    if (rawData != null) {
      final List list = rawData as List;
      return list.map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return null;
  }

  @override
  Future<void> cacheMeals(String category, List<MealModel> meals) async {
    final rawData = meals.map((e) => e.toJson()).toList();
    await _mealsBox.put('cached_meals_$category', rawData);
  }

  @override
  List<MealModel>? getMealsByCategory(String category) {
    final rawData = _mealsBox.get('cached_meals_$category');
    if (rawData != null) {
      final List list = rawData as List;
      return list.map((e) => MealModel.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return null;
  }
}