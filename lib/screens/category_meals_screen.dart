import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meal_list_provider.dart';
import '../providers/view_state.dart';
import '../widgets/meal_card.dart';
import 'recipe_detail_screen.dart';

class CategoryMealsScreen extends StatefulWidget {
  final String categoryId;
  final String categoryTitle;

  const CategoryMealsScreen({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
  });

  @override
  State<CategoryMealsScreen> createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  late final MealListProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = MealListProvider();
    _provider.loadByCategory(widget.categoryTitle);
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.categoryTitle),
        ),
        body: Consumer<MealListProvider>(
          builder: (ctx, provider, child) {
            switch (provider.state) {
              case ViewState.loading:
              case ViewState.initial:
                return const Center(child: CircularProgressIndicator());
              
              case ViewState.noInternet:
              case ViewState.error:
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(provider.errorMessage.isNotEmpty 
                          ? provider.errorMessage 
                          : 'Something went wrong'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => provider.loadByCategory(widget.categoryTitle),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              
              case ViewState.empty:
                return const Center(child: Text('No meals found in this category'));
              
              case ViewState.loaded:
                final meals = provider.meals;
                return ListView.builder(
                  itemCount: meals.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (ctx, index) {
                    final meal = meals[index];
                    return MealListTile(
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
                );
            }
          },
        ),
      ),
    );
  }
}