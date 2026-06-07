import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lottie/lottie.dart';
import '../models/recipe.dart';
import '../services/api.dart';
import 'recipe_detail.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {

  final ApiService apiService = ApiService();


  late Future<List<Recipe>> recipesFuture;

  @override
  void initState() {
    super.initState();

    recipesFuture = apiService.getRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('🍽️ Recipes'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),


      body: FutureBuilder<List<Recipe>>(
        future: recipesFuture,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoading();
          }


          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          // CASE 3: We got data back!
          final recipes = snapshot.data!;
          return _buildRecipeList(recipes);
        },
      ),
    );
  }


  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Lottie.asset(
            'assets/animations/cook.json',
            width: 150,
            height: 150,
            errorBuilder: (context, error, stack) {

              return const CircularProgressIndicator(color: Colors.blue);
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Loading recipes...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }


  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Could not load recipes.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {

                setState(() {
                  recipesFuture = apiService.getRecipes();
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildRecipeList(List<Recipe> recipes) {
    return ListView.builder(

      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];


        return _buildRecipeCard(recipe);
      },
    );
  }


  Widget _buildRecipeCard(Recipe recipe) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

      child: InkWell(
        onTap: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailScreen(recipeId: recipe.id),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Hero(
              tag: 'recipe-${recipe.id}',
              child: CachedNetworkImage(
                imageUrl: recipe.image,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 180,
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 180,
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, size: 48),
                ),
              ),
            ),


            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe name
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),


                  Row(
                    children: [
                      const Icon(Icons.public, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(recipe.cuisine, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(width: 16),
                      const Icon(Icons.bar_chart, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(recipe.difficulty, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 6),


                  Row(
                    children: [
                      const Icon(Icons.timer, size: 14, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text('${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min'),
                      const SizedBox(width: 16),
                      const Icon(Icons.local_fire_department, size: 14, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text('${recipe.caloriesPerServing} cal'),
                      const SizedBox(width: 16),
                      const Icon(Icons.people, size: 14, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text('${recipe.servings} servings'),
                    ],
                  ),
                  const SizedBox(height: 6),


                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(recipe.rating.toStringAsFixed(1)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}