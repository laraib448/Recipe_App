import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favourites_storage.dart';

class FavouritesProvider extends ChangeNotifier {
  final FavouritesStorage _storage = FavouritesStorage();
  final List<Meal> _favourites = [];

  List<Meal> get favourites => _favourites;

  bool get hasFavourites => _favourites.isNotEmpty;
  int get count => _favourites.length;

  bool isFavourite(Meal meal) {
    return _favourites.any((m) => m.id == meal.id);
  }

  bool isFavouriteById(String id) {
    return _favourites.any((m) => m.id == id);
  }

  Future<void> loadFavourites() async {
    final loaded = await _storage.loadFavourites();
    _favourites.clear();
    _favourites.addAll(loaded);
    notifyListeners();
  }

  Future<void> toggleFavourite(Meal meal) async {
    if (isFavourite(meal)) {
      _favourites.removeWhere((m) => m.id == meal.id);
    } else {
      _favourites.add(meal);
    }
    await _storage.saveFavourites(_favourites);
    notifyListeners();
  }

  Future<void> clearFavourites() async {
    _favourites.clear();
    await _storage.clearFavourites();
    notifyListeners();
  }
}