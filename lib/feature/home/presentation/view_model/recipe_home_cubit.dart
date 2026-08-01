// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:reciepe_app/feature/home/domain/entity/home_category_entity.dart';
// import 'package:reciepe_app/feature/home/domain/entity/home_meal_entity.dart';
// import 'package:reciepe_app/feature/home/domain/use_case/home_get_category_use_case.dart';
// import 'package:reciepe_app/feature/home/domain/use_case/home_get_meals_use_case.dart';
// import 'package:reciepe_app/feature/home/presentation/view_model/recipe_home_state.dart';

// class RecipeHomeCubit extends Cubit<RecipeHomeState> {
//   // ApiService apiService;
//   HomeGetCategoryUseCase homeGetCategoryUseCase;
//   HomeGetMealsUseCase homeGetMealsUseCase;
//   RecipeHomeCubit(
//     this.homeGetCategoryUseCase,
//     this.homeGetMealsUseCase,
//     super.initialState,
//   );

//   List<CategoryEntity> _categories = [];
//   List<MealEntity> _meals = [];

//   Future<void> fetchCategories() async {
//     emit(RecipeHomeLoading());
//     final result = await homeGetCategoryUseCase.invoke();
//     result.fold((failure) => emit(RecipeHomeFailure(failure.errorMessage)), (
//       categories,
//     ) async {
//       _categories = categories;
//       emit(RecipeHomeSuccess(_categories, _meals));
//       if (categories.isNotEmpty) {
//         await getMealsByCategory(categories.first.strCategory);//!!!!!!!!!
//       }
//     });
//   }

//   Future<void> getMealsByCategory(String category) async {
//     final result = await homeGetMealsUseCase.invoke(category);
//     result.fold((failure) => emit(RecipeHomeFailure(failure.errorMessage)), (
//       meals,
//     ) {
//       _meals = meals;
//       emit(RecipeHomeSuccess(_categories, _meals));
//     });
//   }
// }
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reciepe_app/feature/home/domain/entity/home_category_entity.dart';
import 'package:reciepe_app/feature/home/domain/entity/home_meal_entity.dart';
import 'package:reciepe_app/feature/home/domain/use_case/home_get_category_use_case.dart';
import 'package:reciepe_app/feature/home/domain/use_case/home_get_meals_use_case.dart';
import 'package:reciepe_app/feature/home/presentation/view_model/recipe_home_state.dart';

class RecipeHomeCubit extends Cubit<RecipeHomeState> {
  final HomeGetCategoryUseCase homeGetCategoryUseCase;
  final HomeGetMealsUseCase homeGetMealsUseCase;

  RecipeHomeCubit(
    this.homeGetCategoryUseCase,
    this.homeGetMealsUseCase,
    super.initialState,
  );

  List<CategoryEntity> _categories = [];
  List<MealEntity> _meals = [];
  String selectedCategoryName = ''; // 👈 حفظ التصنيف الحالي

  Future<void> fetchCategories() async {
    emit(RecipeHomeLoading());
    final result = await homeGetCategoryUseCase.invoke();

    result.fold((failure) => emit(RecipeHomeFailure(failure.errorMessage)), (
      categories,
    ) async {
      _categories = categories;
      if (categories.isNotEmpty) {
        selectedCategoryName = categories.first.strCategory;
        await getMealsByCategory(selectedCategoryName);
      } else {
        emit(RecipeHomeSuccess(_categories, []));
      }
    });
  }

  Future<void> getMealsByCategory(String category) async {
    selectedCategoryName = category;

    // إذا كان لدينا تصنيفات جاهزة، نعرض Loading للوجبات فقط ولا نمسح التصنيفات
    if (_categories.isNotEmpty) {
      emit(RecipeHomeSuccess(_categories, [], true));
    } else {
      emit(RecipeHomeLoading());
    }

    final result = await homeGetMealsUseCase.invoke(category);

    result.fold(
      (failure) {
        // إذا فشل تحميل الوجبات والتصنيفات موجودة، نرجع بالفشل مع الحفاظ على التصنيفات
        emit(RecipeHomeFailure(failure.errorMessage));
      },
      (meals) {
        _meals = meals;
        emit(RecipeHomeSuccess(_categories, _meals));
      },
    );
  }

  // 👈 ميثود لعمل اعادة محاولة بناءً على آخر حالة
  Future<void> retry() async {
    if (_categories.isEmpty) {
      await fetchCategories();
    } else {
      await getMealsByCategory(selectedCategoryName);
    }
  }
}
