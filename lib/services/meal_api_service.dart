import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/category.dart' as models;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _getJson(String path) async {
    final uri = Uri.parse('$_baseUrl$path');
    http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 15));
    } catch (e) {
      throw ApiException('Unable to reach the server. Please try again.');
    }

    if (response.statusCode != 200) {
      throw ApiException('Server error (${response.statusCode}). Please try again.');
    }

    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw ApiException('Received an unexpected response from the server.');
    }
  }

  Future<List<models.Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final list = data['categories'] as List<dynamic>?;
    if (list == null) return [];
    return list
        .map((e) => models.Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _getJson('/filter.php?c=${Uri.encodeComponent(category)}');
    return _parseMealsList(data);
  }

  Future<List<Meal>> fetchMealsByArea(String area) async {
    final data = await _getJson('/filter.php?a=${Uri.encodeComponent(area)}');
    return _parseMealsList(data);
  }

  Future<List<Meal>> fetchMealsByIngredient(String ingredient) async {
    final data = await _getJson('/filter.php?i=${Uri.encodeComponent(ingredient)}');
    return _parseMealsList(data);
  }

  Future<List<String>> fetchAreas() async {
    final data = await _getJson('/list.php?a=list');
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list
        .map((e) => (e as Map<String, dynamic>)['strArea']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<List<String>> fetchIngredients() async {
    final data = await _getJson('/list.php?i=list');
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list
        .map((e) => (e as Map<String, dynamic>)['strIngredient']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<List<Meal>> searchMealsByName(String query) async {
    final data = await _getJson('/search.php?s=${Uri.encodeComponent(query)}');
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Meal?> fetchMealById(String id) async {
    final data = await _getJson('/lookup.php?i=${Uri.encodeComponent(id)}');
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }

  Future<Meal?> fetchRandomMeal() async {
    final data = await _getJson('/random.php');
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }

  List<Meal> _parseMealsList(Map<String, dynamic> data) {
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }
}