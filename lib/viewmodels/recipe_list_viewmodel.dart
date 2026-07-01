import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/api.dart';

enum LoadStatus { loading, success, error }

class RecipeListViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // private, only read cant change
  List<Recipe> _recipes = [];
  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';

  // public, view can use
  List<Recipe> get recipes => _recipes;
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;

  RecipeListViewModel() {
    fetchRecipes();
  }

Future<void> fetchRecipes() async {
_status = LoadStatus.loading;
notifyListeners();

try {
_recipes = await _apiService.getRecipes();
_status = LoadStatus.success;
} catch (e) {
_errorMessage = e.toString();
_status = LoadStatus.error;
}

notifyListeners();
}}