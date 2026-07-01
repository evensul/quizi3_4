import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lottie/lottie.dart';
import '../models/recipe.dart';
import '../viewmodels/recipe_list_viewmodel.dart';
import 'recipe_detail.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen>
    with SingleTickerProviderStateMixin {
  //  EXPLICIT ANIMATION
  // AnimationController explicit
  // SingleTickerProviderStateMixin
  late AnimationController _listAnimationController;

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
  }

  @override
  void dispose() {
    // memry freeing
    _listAnimationController.dispose();
    super.dispose();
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
      body: Consumer<RecipeListViewModel>(
        builder: (context, viewModel, child) {
          switch (viewModel.status) {
            case LoadStatus.loading:
              return _buildLoading();
            case LoadStatus.error:
              return _buildError(viewModel.errorMessage, viewModel);
            case LoadStatus.success:
            // animation handling, start if it hasnt started
              if (_listAnimationController.status == AnimationStatus.dismissed) {
                Future.delayed(const Duration(milliseconds: 100), () {
                  if (mounted) _listAnimationController.forward();
                });
              }
              return _buildRecipeList(context, viewModel.recipes);
          }
        },
      ),
    );
  }

  // loading state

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

  // error state

  Widget _buildError(String error, RecipeListViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Couldnt load recipes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => viewModel.fetchRecipes(),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Try again',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // success state , layout builder

  Widget _buildRecipeList(BuildContext context, List<Recipe> recipes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 600;

        if (isTablet) {
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return _buildAnimatedCard(context, recipes[index], index);
            },
          );
        } else {
          return ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return _buildAnimatedCard(context, recipes[index], index);
            },
          );
        }
      },
    );
  }

  // ── EXPLICIT ANIMATION
  // Stagger for animation

  Widget _buildAnimatedCard(BuildContext context, Recipe recipe, int index) {
    final start = (index * 0.05).clamp(0.0, 0.8);
    final end = (start + 0.4).clamp(0.0, 1.0);

    // Interval tells this animation: "only run during this slice of the controller"
    final curvedAnimation = CurvedAnimation(
      parent: _listAnimationController,
      curve: Interval(start, end, curve: Curves.easeOut),
    );

    // Slide transition, 1.0 - full screen
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1.0, 0), // full for better show
        end: Offset.zero,
      ).animate(curvedAnimation),
      // FadeTransition
      child: FadeTransition(
        opacity: Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(curvedAnimation),
        child: _buildRecipeCard(context, recipe),
      ),
    );
  }

  // Recipe card - barati (tito)

  Widget _buildRecipeCard(BuildContext context, Recipe recipe) {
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
                      Text(
                        recipe.cuisine,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.bar_chart, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        recipe.difficulty,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.timer, size: 14, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text('${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min'),
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.local_fire_department,
                        size: 14,
                        color: Colors.blue,
                      ),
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
                      const Icon(Icons.star, size: 14, color: Colors.lightBlue),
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