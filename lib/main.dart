import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/recipe_service.dart';
import 'services/storage_service.dart';

import 'viewmodels/recipe_viewmodel.dart';
import 'viewmodels/cookbook_viewmodel.dart';

import 'views/home_view.dart';
import 'views/search_view.dart';
import 'views/cookbook_view.dart';

import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        Provider<RecipeService>(
          create: (_) => RecipeService(),
          dispose: (_, service) => service.dispose(),
        ),
        Provider<StorageService>(create: (_) => StorageService()),
        ChangeNotifierProvider<RecipeViewModel>(
          lazy: false,
          create: (context) => RecipeViewModel(context.read<RecipeService>())
            ..loadCategories()
            ..loadFeaturedRecipe(),
        ),
        ChangeNotifierProvider<CookbookViewModel>(
          lazy: false,
          create: (context) =>
              CookbookViewModel(context.read<StorageService>())..loadCookbook(),
        ),
      ],
      child: const CookbookApp(),
    ),
  );
}

class CookbookApp extends StatelessWidget {
  const CookbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cookbook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomeView(),
    SearchView(),
    CookbookView(),
  ];

  static const List<String> _titles = ['Cookbook', 'Search', 'My Cookbook'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: _screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Cookbook',
          ),
        ],
      ),
    );
  }
}
