import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;

import '../models/recipe.dart';
import '../models/category.dart';

class RecipeService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  RecipeService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? parameters,
  ]) async {
    final uri = Uri.parse('$_baseUrl/$endpoint')
        .replace(queryParameters: parameters);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Failed to load data (${response.statusCode})');
    }

    return compute(_decodeJson, response.body);
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final data = await _get('search.php', {'s': query});

    return _parseRecipes(data);
  }

  Future<List<Recipe>> getRecipesByCategory(String category) async {
    final data = await _get('filter.php', {'c': category});

    return _parseRecipes(data);
  }

  Future<List<Recipe>> getRecipesByIngredient(String ingredient) async {
    final data = await _get('filter.php', {'i': ingredient});

    return _parseRecipes(data);
  }

  Future<List<Recipe>> getRecipesByArea(String area) async {
    final data = await _get('filter.php', {'a': area});

    return _parseRecipes(data);
  }

  Future<Recipe?> getRecipeById(String id) async {
    final data = await _get('lookup.php', {'i': id});

    final recipes = _parseRecipes(data);

    return recipes.isEmpty ? null : recipes.first;
  }

  Future<Recipe?> getRandomRecipe() async {
    final data = await _get('random.php');

    final recipes = _parseRecipes(data);

    return recipes.isEmpty ? null : recipes.first;
  }

  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');

    final categories = data['categories'] as List? ?? [];

    return categories
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  List<Recipe> _parseRecipes(Map<String, dynamic> data) {
    final meals = data['meals'] as List? ?? [];

    return meals
        .map((item) => Recipe.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void dispose() {
    _client.close();
  }
}

Map<String, dynamic> _decodeJson(String body) {
  return jsonDecode(body) as Map<String, dynamic>;
}
