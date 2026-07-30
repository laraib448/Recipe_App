import 'package:flutter/foundation.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../services/connectivity_service.dart';
import 'view_state.dart';

class RecipeDetailProvider extends ChangeNotifier {
  final MealApiService _api = MealApiService();
  final ConnectivityService _connectivity = ConnectivityService();

  ViewState _state = ViewState.initial;
  ViewState get state => _state;

  Meal? _meal;
  Meal? get meal => _meal;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> loadMealById(String id) async {
    _state = ViewState.loading;
    notifyListeners();

    final connected = await _connectivity.isConnected;
    if (!connected) {
      _state = ViewState.noInternet;
      notifyListeners();
      return;
    }

    try {
      final result = await _api.fetchMealById(id);
      _meal = result;
      _state = result == null ? ViewState.empty : ViewState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = ViewState.error;
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  Future<void> loadRandomMeal() async {
    _state = ViewState.loading;
    notifyListeners();

    final connected = await _connectivity.isConnected;
    if (!connected) {
      _state = ViewState.noInternet;
      notifyListeners();
      return;
    }

    try {
      final result = await _api.fetchRandomMeal();
      _meal = result;
      _state = result == null ? ViewState.empty : ViewState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = ViewState.error;
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = ViewState.error;
    }
    notifyListeners();
  }
}