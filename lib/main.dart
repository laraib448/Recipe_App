import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/category_provider.dart';
import 'providers/favourites_provider.dart';
import 'providers/meal_list_provider.dart';
import 'providers/recipe_detail_provider.dart';
import 'screens/main_shell.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => MealListProvider()),
        ChangeNotifierProvider(create: (_) => RecipeDetailProvider()),
        ChangeNotifierProvider(
          create: (_) {
            final provider = FavouritesProvider();
            // Load favourites on app start
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.loadFavourites();
            });
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Recipe App',
        theme: buildAppTheme(),
        home: const MainShell(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}