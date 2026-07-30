import 'package:reciepe_app/core/network/api_service.dart';
import 'package:reciepe_app/feature/meal_details/data/data_sources/meal_details_data_sources.dart';
import 'package:reciepe_app/feature/meal_details/data/model/meal_details_model.dart';


class MealDetailsRemoteDataSourceImp implements MealDetailsDataSource {
  final ApiService apiService;

  MealDetailsRemoteDataSourceImp(this.apiService);

  late final dio = apiService.dio;

  @override
  Future<MealDetailModel> getMealDetails(String mealId) async {
    final response = await dio.get(
      "/lookup.php",
      queryParameters: {"i": mealId},
    );

    if (response.statusCode! >= 200 && response.statusCode! < 300) {
      final jsonRes = response.data["meals"] as List;
      if (jsonRes.isNotEmpty) {
        return MealDetailModel.fromJson(jsonRes.first);
      } else {
        throw Exception("Meal details not found");
      }
    } else {
      final errorMessage = response.data["message"] ?? "Something went wrong";
      throw Exception(errorMessage);
    }
  }
}