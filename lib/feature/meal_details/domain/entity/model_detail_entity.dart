class IngredientEntity {
  final String name;
  final String measure;

  IngredientEntity({required this.name, required this.measure});
}
class MealDetailEntity {
  final String idMeal;
  final String strMeal;
  final String strCategory;
  final String strArea;
  final String strInstructions;
  final String strMealThumb;
  final String strTags;
  final String strYoutube;
  final String strSource;
  final List<IngredientEntity> ingredients;

  MealDetailEntity({
    this.idMeal = '',
    this.strMeal = '',
    this.strCategory = '',
    this.strArea = '',
    this.strInstructions = '',
    this.strMealThumb = '',
    this.strTags = '',
    this.strYoutube = '',
    this.strSource = '',
    this.ingredients = const [],
  });
}