import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/favourites_provider.dart';
import '../providers/meal_list_provider.dart';
import '../providers/recipe_detail_provider.dart';
import '../providers/view_state.dart';
import '../utils/app_theme.dart';
import '../widgets/meal_card.dart';  // Keep this one
import '../widgets/state_views.dart';
import 'category_meals_screen.dart';
import 'recipe_detail_screen.dart';
import 'categories_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final MealListProvider _popularProvider;
  late final RecipeDetailProvider _mealOfDayProvider;

  @override
  void initState() {
    super.initState();
    _popularProvider = MealListProvider();
    _mealOfDayProvider = RecipeDetailProvider();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
      _mealOfDayProvider.loadRandomMeal();
      _popularProvider.loadByCategory('Chicken');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _popularProvider.dispose();
    _mealOfDayProvider.dispose();
    super.dispose();
  }

void _goToSearch(String query) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const SearchScreen(), // Directly open SearchScreen
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(
  leading: Padding(
    padding: const EdgeInsets.all(0.0), // Controls how much space around the image
    child: Image.asset(
      'assets/launcher_icon.png',     // Your app icon from assets
      fit: BoxFit.contain,            // Ensures the image fits without stretching
    ),
  ),
        title: Text('Home', style: AppTextStyles.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () {
              // Profile - could navigate to a profile screen or show dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile coming soon!')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<CategoryProvider>().loadCategories();
          await _popularProvider.loadByCategory('Chicken');
          await _mealOfDayProvider.loadRandomMeal();
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          children: [
            const SizedBox(height: AppSpacing.sm),
            GestureDetector(
              onTap: () => _goToSearch(''),
              child: AbsorbPointer(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search recipes, ingredients...',
                    hintStyle: AppTextStyles.body.copyWith(color: AppColors.textGrey),
                    prefixIcon: const Icon(Icons.search, color: AppColors.textGrey),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.4)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            _SectionHeader(
              title: 'Meal of the Day',
              onSeeAll: () {
                _mealOfDayProvider.loadRandomMeal();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _MealOfTheDayCard(provider: _mealOfDayProvider),
            const SizedBox(height: AppSpacing.lg),

            _SectionHeader(
              title: 'Categories',
              onSeeAll: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CategoriesScreen()),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 96,
              child: _buildCategoryStrip(categoryProvider),
            ),
            const SizedBox(height: AppSpacing.lg),

            _SectionHeader(
              title: 'Popular Recipes',
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CategoriesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedBuilder(
              animation: _popularProvider,
              builder: (context, _) => _buildPopularSection(),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryStrip(CategoryProvider provider) {
    if (provider.state == ViewState.loading || provider.state == ViewState.initial) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (provider.state == ViewState.error || provider.state == ViewState.noInternet) {
      return Center(
        child: TextButton.icon(
          onPressed: () => provider.loadCategories(),
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Retry'),
        ),
      );
    }
    final cats = provider.categories;
    if (cats.isEmpty) {
      return Center(child: Text('No categories found', style: AppTextStyles.label));
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: cats.length > 8 ? 8 : cats.length,
      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (context, i) {
        final cat = cats[i];
        return GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CategoryMealsScreen(
              categoryId: cat.id,
              categoryTitle: cat.name,
            ),
          )),
          child: SizedBox(
            width: 64,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.chipBg,
                  backgroundImage: CachedNetworkImageProvider(cat.imageUrl),
                ),
                const SizedBox(height: 6),
                Text(
                  cat.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPopularSection() {
    switch (_popularProvider.state) {
      case ViewState.loading:
      case ViewState.initial:
        return const SizedBox(height: 160, child: LoadingView());
      case ViewState.error:
        return SizedBox(
          height: 160,
          child: ErrorRetryView(
            message: _popularProvider.errorMessage,
            onRetry: () => _popularProvider.loadByCategory('Chicken'),
          ),
        );
      case ViewState.noInternet:
        return SizedBox(
          height: 160,
          child: NoInternetView(onRetry: () => _popularProvider.loadByCategory('Chicken')),
        );
      case ViewState.empty:
        return const SizedBox(height: 160, child: EmptyView());
      case ViewState.loaded:
        final meals = _popularProvider.meals.take(6).toList();
        return SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: meals.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final meal = meals[i];
              return SizedBox(
                width: 140,
                child: MealCard(
                  meal: meal,
                 onTap: () => Navigator.of(context).push(MaterialPageRoute(
  builder: (_) => RecipeDetailScreen(meal: meal),
)),
                  metaLabel: '30 min',
                ),
              );
            },
          ),
        );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.subTitle),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            'See All',
            style: AppTextStyles.label.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _MealOfTheDayCard extends StatelessWidget {
  final RecipeDetailProvider provider;
  const _MealOfTheDayCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        if (provider.state == ViewState.loading || provider.state == ViewState.initial) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.chipBg,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        if (provider.state == ViewState.error || provider.state == ViewState.noInternet) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.chipBg,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: Center(
              child: TextButton.icon(
                onPressed: () => provider.loadRandomMeal(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ),
          );
        }
        final meal = provider.meal;
        if (meal == null) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.chipBg,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: Center(child: Text('No recipe found', style: AppTextStyles.label)),
          );
        }
        return GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
  builder: (_) => RecipeDetailScreen(meal: meal),
)),
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: meal.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: AppColors.chipBg),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.chipBg,
                    child: const Icon(Icons.restaurant, size: 48),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Consumer<FavouritesProvider>(
                    builder: (context, favProvider, child) {
                      final isFav = favProvider.isFavourite(meal);
                      return GestureDetector(
                        onTap: () => favProvider.toggleFavourite(meal),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? AppColors.favouriteRed : AppColors.textGrey,
                            size: 18,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.title,
                        style: AppTextStyles.title.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (meal.area.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                meal.area,
                                style: AppTextStyles.label.copyWith(color: Colors.white),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time, size: 12, color: Colors.white),
                                const SizedBox(width: 4),
                                Text(
                                  '30 min',
                                  style: AppTextStyles.label.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

