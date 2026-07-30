import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/view_state.dart';
import '../models/category.dart' as models;
import 'category_meals_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();

    if (provider.state == ViewState.initial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.loadCategories();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      body: _buildContent(provider, context),
    );
  }

  Widget _buildContent(CategoryProvider provider, BuildContext context) {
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
                  : 'No internet connection'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => provider.loadCategories(),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      
      case ViewState.empty:
        return const Center(child: Text('No categories found'));
      
      case ViewState.loaded:
        final categories = provider.categories;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.85,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return _CategoryCard(
              category: category,
              onTap: () => _navigateToCategoryMeals(context, category),
            );
          },
        );
    }
  }

  void _navigateToCategoryMeals(BuildContext context, models.Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryMealsScreen(
          categoryId: category.id,
          categoryTitle: category.name,
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final models.Category category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  category.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.food_bank, size: 48),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}