import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cookbook/main.dart';

void main() {
  testWidgets('Bottom navigation switches screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigation()));

    expect(find.text('Discover Recipes'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Search Recipes'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Cookbook'));

    await tester.pumpAndSettle();

    expect(find.text('My Cookbook'), findsWidgets);
  });
}
