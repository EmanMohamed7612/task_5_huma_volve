// import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';
// import 'package:reciepe_app/core/error/error_handler.dart';
// import 'package:reciepe_app/core/error/failure.dart';
// import 'package:reciepe_app/feature/home/data/data_sources/home_data_source.dart';
// import 'package:reciepe_app/feature/home/domain/entity/home_category_entity.dart';
// import 'package:reciepe_app/feature/home/domain/entity/home_meal_entity.dart';
// import 'package:reciepe_app/feature/home/domain/repository/home_repository.dart';

// class HomeRepositoryImp implements HomeRepository {
//   final HomeDataSource dataSource;
//   HomeRepositoryImp(this.dataSource);
//   @override
//   Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
//     try {
//       final response = await dataSource.getCategories();
//       final categories = response.map((e) => e.toEntity()).toList();
//       return right(categories);
//     } on DioException catch (e) {
//       return left(HandleError.handle(e));
//     }
//   }

//   @override
//   Future<Either<Failure, List<MealEntity>>> getMealsByCategory(
//     String category,
//   ) async {
//     try {
//       final response = await dataSource.getMealsByCategory(category);
//       final meals = response.map((e) => e.toEntity()).toList();
//       return right(meals);
//     } on DioException catch (e) {
//       return left(HandleError.handle(e));
//     }
//   }
// }
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:reciepe_app/core/error/error_handler.dart';
import 'package:reciepe_app/core/error/failure.dart';
import 'package:reciepe_app/feature/home/data/data_sources/home_data_source.dart';
import 'package:reciepe_app/feature/home/data/data_sources/home_local_data_source.dart';
import 'package:reciepe_app/feature/home/domain/entity/home_category_entity.dart';
import 'package:reciepe_app/feature/home/domain/entity/home_meal_entity.dart';
import 'package:reciepe_app/feature/home/domain/repository/home_repository.dart';

class HomeRepositoryImp implements HomeRepository {
  final HomeDataSource remoteDataSource;
  final HomeLocalDataSource localDataSource;

  HomeRepositoryImp(this.remoteDataSource, this.localDataSource);

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      // 1. Try getting remote data
      final response = await remoteDataSource.getCategories();
      
      // 2. Save in Hive
      await localDataSource.cacheCategories(response);

      final categories = response.map((e) => e.toEntity()).toList();
      return right(categories);
    } on DioException catch (e) {
      // 3. Fallback to Hive if offline or network error
      final cachedData = localDataSource.getCategories();
      if (cachedData != null && cachedData.isNotEmpty) {
        final categories = cachedData.map((e) => e.toEntity()).toList();
        return right(categories);
      }
      return left(HandleError.handle(e));
    } catch (e) {
      return left(Failure("Something went wrong"));
    }
  }

  @override
  Future<Either<Failure, List<MealEntity>>> getMealsByCategory(String category) async {
    try {
      // 1. Try getting remote data
      final response = await remoteDataSource.getMealsByCategory(category);
      
      // 2. Save in Hive
      await localDataSource.cacheMeals(category, response);

      final meals = response.map((e) => e.toEntity()).toList();
      return right(meals);
    } on DioException catch (e) {
      // 3. Fallback to Hive if offline
      final cachedMeals = localDataSource.getMealsByCategory(category);
      if (cachedMeals != null && cachedMeals.isNotEmpty) {
        final meals = cachedMeals.map((e) => e.toEntity()).toList();
        return right(meals);
      }
      return left(HandleError.handle(e));
    } catch (e) {
      return left(Failure("Something went wrong"));
    }
  }
}
