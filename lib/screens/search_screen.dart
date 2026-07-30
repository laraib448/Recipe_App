import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/meal_list_provider.dart';
import '../providers/view_state.dart';
import '../widgets/meal_card.dart';
import '../utils/app_theme.dart';
import '../widgets/state_views.dart';
import 'recipe_detail_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = MealListProvider();
        provider.reset();
        return provider;
      },
      child: const _SearchScreenContent(),
    );
  }
}

class _SearchScreenContent extends StatefulWidget {
  const _SearchScreenContent();

  @override
  State<_SearchScreenContent> createState() => _SearchScreenContentState();
}

class _SearchScreenContentState extends State<_SearchScreenContent> {
  final TextEditingController _searchController = TextEditingController();
  String _lastQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    final trimmedQuery = query.trim();
    _lastQuery = trimmedQuery;

    if (trimmedQuery.isEmpty) {
      context.read<MealListProvider>().reset();
      return;
    }

    context.read<MealListProvider>().search(trimmedQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<MealListProvider>().reset();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                setState(() {});
                if (value.length >= 2) {
                  _performSearch(value);
                } else if (value.isEmpty) {
                  context.read<MealListProvider>().reset();
                }
              },
              onSubmitted: (value) {
                if (value.isNotEmpty && value.length >= 2) {
                  _performSearch(value);
                }
              },
            ),
          ),
        ),
      ),
      body: Consumer<MealListProvider>(
        builder: (context, provider, child) {
          return _buildContent(provider);
        },
      ),
    );
  }

  Widget _buildContent(MealListProvider provider) {
    switch (provider.state) {
      case ViewState.initial:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ✅ All 'const' removed below
              const Icon(Icons.search, size: 64, color: AppColors.textGrey),
              const SizedBox(height: 16),
              Text('Search for recipes', style: AppTextStyles.subTitle),
              const SizedBox(height: 8),
              Text('Type at least 2 characters to start', style: AppTextStyles.label),
            ],
          ),
        );

      case ViewState.loading:
        return const LoadingView(message: 'Searching for recipes...');

      case ViewState.error:
        return ErrorRetryView(
          title: 'Oops! Something went wrong.',
          message: provider.errorMessage.isNotEmpty
              ? provider.errorMessage
              : 'Please try again later.',
          onRetry: () {
            if (_lastQuery.isNotEmpty) {
              provider.search(_lastQuery);
            }
          },
        );

      case ViewState.noInternet:
        return NoInternetView(
          onRetry: () {
            if (_lastQuery.isNotEmpty) {
              provider.search(_lastQuery);
            }
          },
        );

      case ViewState.empty:
        return EmptyView(
          title: 'No recipes found',
          subtitle: 'Try searching something else',
          actionLabel: 'Clear Search',
          onAction: () {
            _searchController.clear();
            provider.reset();
            setState(() {});
          },
        );

      case ViewState.loaded:
        final meals = provider.meals;
        if (meals.isEmpty) {
          return EmptyView(
            title: 'No recipes found',
            subtitle: 'Try searching something else',
            actionLabel: 'Clear Search',
            onAction: () {
              _searchController.clear();
              provider.reset();
              setState(() {});
            },
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: meals.length,
          itemBuilder: (context, index) {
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
  }
}