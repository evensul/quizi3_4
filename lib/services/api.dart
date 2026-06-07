import 'package:dio/dio.dart';
import '../models/recipe.dart';

class ApiService {
  final Dio dio = Dio(BaseOptions(
    baseUrl: 'https://dummyjson.com',
  ));


  Future<List<Recipe>> getRecipes() async {
    await Future.delayed(const Duration(seconds: 6)); //  animaciis sanaxavad
    final response = await dio.get('/recipes');
    final List recipeList = response.data['recipes'];
    return recipeList.map((json) => Recipe.fromJson(json)).toList();
  }


  Future<Recipe> getRecipeById(int id) async {
    final response = await dio.get('/recipes/$id');
    return Recipe.fromJson(response.data);
  }
}