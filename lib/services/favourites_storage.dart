import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/meal.dart';

class FavouritesStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _key = 'favourites';

  Future<void> saveFavourites(List<Meal> favourites) async {
    final List<Map<String, dynamic>> jsonList = 
        favourites.map((meal) => meal.toStorageJson()).toList();
    final String encoded = jsonEncode(jsonList);
    await _storage.write(key: _key, value: encoded);
  }

  Future<List<Meal>> loadFavourites() async {
    final String? encoded = await _storage.read(key: _key);
    if (encoded == null || encoded.isEmpty) return [];
    
    try {
      final List<dynamic> decoded = jsonDecode(encoded);
      return decoded.map((json) => Meal.fromStorageJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> clearFavourites() async {
    await _storage.delete(key: _key);
  }
}