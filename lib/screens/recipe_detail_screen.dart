import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/favourites_provider.dart';
import '../providers/recipe_detail_provider.dart';
import '../providers/view_state.dart';
import '../utils/app_theme.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Meal meal;

  const RecipeDetailScreen({
    super.key,
    required this.meal,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late final RecipeDetailProvider _provider;
  bool _isLoading = false;
  Meal? _meal;

  @override
  void initState() {
    super.initState();
    _provider = RecipeDetailProvider();
    _meal = widget.meal;

    // If the meal doesn't have ingredients, fetch details
    if (widget.meal.ingredients.isEmpty) {
      _fetchDetails();
    }
  }

  Future<void> _fetchDetails() async {
    setState(() => _isLoading = true);
    await _provider.loadMealById(widget.meal.id);
    if (_provider.state == ViewState.loaded && _provider.meal != null) {
      setState(() {
        _meal = _provider.meal;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(_meal?.title ?? 'Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_meal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Recipe not found')),
      );
    }

    final meal = _meal!;

    return Scaffold(
      appBar: AppBar(
        title: Text(meal.title),
        actions: [
          Consumer<FavouritesProvider>(
            builder: (ctx, favProvider, child) {
              final isFav = favProvider.isFavourite(meal);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppColors.favouriteRed : null,
                ),
                onPressed: () => favProvider.toggleFavourite(meal),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (meal.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  meal.imageUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 220,
                    color: AppColors.chipBg,
                    child: const Icon(Icons.image_not_supported, size: 48),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              meal.title,
              style: AppTextStyles.title.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (meal.category.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      meal.category,
                      style: AppTextStyles.label.copyWith(color: AppColors.primary),
                    ),
                  ),
                if (meal.area.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.chipBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(meal.area, style: AppTextStyles.label),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time, size: 14, color: AppColors.textGrey),
                      const SizedBox(width: 4),
                      Text('30 min', style: AppTextStyles.label),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (meal.ingredients.isNotEmpty) ...[
              Text('Ingredients', style: AppTextStyles.subTitle),
              const SizedBox(height: 12),
              ...meal.ingredients.map((ingredient) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(ingredient, style: AppTextStyles.body)),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 24),
            ],
            if (meal.instructions.isNotEmpty) ...[
              Text('Instructions', style: AppTextStyles.subTitle),
              const SizedBox(height: 12),
              ...meal.instructions.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${entry.key + 1}',
                            style: AppTextStyles.label.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(entry.value, style: AppTextStyles.body),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 24),
            ],
            Consumer<FavouritesProvider>(
              builder: (ctx, favProvider, child) {
                final isFav = favProvider.isFavourite(meal);
                return SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => favProvider.toggleFavourite(meal),
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? AppColors.favouriteRed : AppColors.primary,
                    ),
                    label: Text(
                      isFav ? 'Remove from Favourites' : 'Add to Favourites',
                      style: AppTextStyles.body.copyWith(
                        color: isFav ? AppColors.favouriteRed : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: isFav ? AppColors.favouriteRed : AppColors.primary,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}