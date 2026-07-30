import 'package:flutter/foundation.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../services/connectivity_service.dart';
import 'view_state.dart';

enum MealListMode { category, area, ingredient, search, random }

class MealListProvider extends ChangeNotifier {
  final MealApiService _api = MealApiService();
  final ConnectivityService _connectivity = ConnectivityService();

  ViewState _state = ViewState.initial;
  ViewState get state => _state;

  List<Meal> _meals = [];
  List<Meal> get meals => _meals;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  String _title = '';
  String get title => _title;

  MealListMode _mode = MealListMode.category;
  MealListMode get mode => _mode;

  Future<void> loadByCategory(String category) => _load(
        mode: MealListMode.category,
        title: category,
        fetcher: () => _api.fetchMealsByCategory(category),
      );

  Future<void> loadByArea(String area) => _load(
        mode: MealListMode.area,
        title: area,
        fetcher: () => _api.fetchMealsByArea(area),
      );

  Future<void> loadByIngredient(String ingredient) => _load(
        mode: MealListMode.ingredient,
        title: ingredient,
        fetcher: () => _api.fetchMealsByIngredient(ingredient),
      );

  Future<void> search(String query) {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      _meals = [];
      _state = ViewState.initial;
      notifyListeners();
      return Future.value();
    }
    return _load(
      mode: MealListMode.search,
      title: 'Search: $query',
      fetcher: () => _api.searchMealsByName(trimmedQuery),
    );
  }

  Future<void> _load({
    required MealListMode mode,
    required String title,
    required Future<List<Meal>> Function() fetcher,
  }) async {
    _mode = mode;
    _title = title;
    _state = ViewState.loading;
    notifyListeners();

    final connected = await _connectivity.isConnected;
    if (!connected) {
      _state = ViewState.noInternet;
      notifyListeners();
      return;
    }

    try {
      final result = await fetcher();
      _meals = result;
      _state = result.isEmpty ? ViewState.empty : ViewState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = ViewState.error;
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  void reset() {
    _meals = [];
    _state = ViewState.initial;
    _errorMessage = '';
    notifyListeners();
  }
}