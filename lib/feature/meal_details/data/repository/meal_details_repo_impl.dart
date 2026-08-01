// import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';
// import 'package:reciepe_app/core/error/error_handler.dart';
// import 'package:reciepe_app/core/error/failure.dart';
// import 'package:reciepe_app/feature/meal_details/data/data_sources/meal_details_data_sources.dart';
// import 'package:reciepe_app/feature/meal_details/domain/entity/model_detail_entity.dart';
// import 'package:reciepe_app/feature/meal_details/domain/repository/meal_details_repo.dart';

// class MealDetailsRepositoryImp implements MealDetailsRepository {
//   final MealDetailsDataSource dataSource;

//   MealDetailsRepositoryImp(this.dataSource);

//   @override
//   Future<Either<Failure, MealDetailEntity>> getMealDetails(String mealId) async {
//     try {
//       final response = await dataSource.getMealDetails(mealId);
//       return right(response.toEntity());
//     } on DioException catch (e) {
//       return left(HandleError.handle(e));
//     } catch (e) {
//       return left(Failure(e.toString()));
//     }
//   }
// }
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:reciepe_app/core/error/error_handler.dart';
import 'package:reciepe_app/core/error/failure.dart';
import 'package:reciepe_app/feature/meal_details/data/data_sources/meal_details_data_source.dart';
import 'package:reciepe_app/feature/meal_details/data/data_sources/meal_details_data_sources.dart';
import 'package:reciepe_app/feature/meal_details/domain/entity/model_detail_entity.dart';
import 'package:reciepe_app/feature/meal_details/domain/repository/meal_details_repo.dart';

class MealDetailsRepositoryImp implements MealDetailsRepository {
  final MealDetailsDataSource remoteDataSource;
  final MealDetailsLocalDataSource localDataSource;

  MealDetailsRepositoryImp(this.remoteDataSource, this.localDataSource);

  @override
  Future<Either<Failure, MealDetailEntity>> getMealDetails(String mealId) async {
    try {
      // 1. Fetch remote details
      final response = await remoteDataSource.getMealDetails(mealId);

      // 2. Cache in Hive
      await localDataSource.cacheMealDetails(response);

      return right(response.toEntity());
    } on DioException catch (e) {
      // 3. Cache fallback
      final cachedDetail = localDataSource.getMealDetails(mealId);
      if (cachedDetail != null) {
        return right(cachedDetail.toEntity());
      }
      return left(HandleError.handle(e));
    } catch (e) {
      final cachedDetail = localDataSource.getMealDetails(mealId);
      if (cachedDetail != null) {
        return right(cachedDetail.toEntity());
      }
      return left(Failure(e.toString()));
    }
  }
}