import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favourites_provider.dart';
import '../widgets/meal_card.dart';
import '../utils/app_theme.dart';
import 'recipe_detail_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavouritesProvider>();
    final favourites = provider.favourites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: [
          if (favourites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                _showClearDialog(context, provider);
              },
            ),
        ],
      ),
      body: favourites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: AppColors.textGrey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favourites yet',
                    style: AppTextStyles.subTitle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start saving your favourite recipes!',
                    style: AppTextStyles.label,
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: favourites.length,
              itemBuilder: (context, index) {
                final meal = favourites[index];
                return MealCard(
                  meal: meal,
                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RecipeDetailScreen(meal: meal),
    ),
  );
},
                );
              },
            ),
    );
  }

  void _showClearDialog(BuildContext context, FavouritesProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Favourites'),
        content: const Text('Are you sure you want to remove all favourites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.clearFavourites();
              Navigator.pop(ctx);
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}