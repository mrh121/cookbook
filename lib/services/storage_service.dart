import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

class StorageService {
  static const String _cookbookKey = 'saved_recipes';

  final SharedPreferencesAsync _preferences;

  StorageService({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  Future<List<Recipe>> loadRecipes() async {
    final savedData = await _preferences.getString(_cookbookKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(savedData) as List<dynamic>;

    return decoded
        .map((item) => Recipe.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRecipes(List<Recipe> recipes) async {
    final encoded = jsonEncode(
      recipes.map((recipe) => recipe.toJson()).toList(),
    );

    await _preferences.setString(_cookbookKey, encoded);
  }

  Future<void> clearRecipes() async {
    await _preferences.remove(_cookbookKey);
  }
}
