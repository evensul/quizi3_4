import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/api.dart';

enum LoadStatus { loading, success, error }

class RecipeDetailViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  Recipe? _recipe;
  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';

  Recipe? get recipe => _recipe;
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;

  RecipeDetailViewModel(int recipeId) {
    fetchRecipe(recipeId);
  }

  Future<void> fetchRecipe(int id) async {
    _status = LoadStatus.loading;
    notifyListeners();

    try {
      _recipe = await _apiService.getRecipeById(id);
      _status = LoadStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = LoadStatus.error;
    }

    notifyListeners();
  }
}