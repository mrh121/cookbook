# Cookbook - Matthew Harvey

Cookbook is a Flutter mobile application that helps users discover,
search, explore, and save recipes from around the world. The application
combines a public recipe API with persistent local storage to provide
an interactive and personalized cooking experience.

Developed for CS 1635.

## Features

### Discover
- Discover a randomly selected featured recipe.
- Refresh the featured recipe for new meal ideas.
- Browse recipes by food category.
- Explore recipes through a responsive card-based interface.

### Search
- Search recipes by name.
- Search recipes by ingredient.
- View matching recipes in a responsive layout.
- Receive clear feedback when no results are available.

### Recipe Details
- View recipe images, categories, and cuisine information.
- Explore ingredient lists and measurements.
- Read detailed cooking instructions.
- Save or remove recipes using bookmark controls.

### My Cookbook
- Save favorite recipes to a personal collection.
- Remove recipes from the collection.
- Preserve saved recipes between application sessions.
- Access saved ingredients and cooking instructions without
  additional API requests.

## Advanced Features

### Hero Animations

Cookbook uses Flutter's Hero widget to create animated transitions
between recipe cards and recipe detail screens.

When a user selects a recipe, its image transitions smoothly from
the browsing interface into the detailed recipe view. Unique Hero
tags distinguish recipes across different screens.

### Swipe Gestures

Cookbook implements interactive swipe gestures using Flutter's
Dismissible widget.

- Swipe right to save a recipe.
- Swipe left to remove a saved recipe.
- Bookmark buttons provide an alternative to swipe gestures.
- Colored backgrounds communicate the intended action.
- Loading indicators provide feedback during cookbook updates.
- Snackbars communicate successful and unsuccessful operations.

Cookbook modifications are coordinated through the ViewModel to
prevent overlapping save operations.

## Application Architecture

Cookbook follows the Model-View-ViewModel (MVVM) architectural
pattern using Provider for dependency injection and state management.

### Model

The model layer contains immutable data objects representing
recipes, ingredients, and categories.

Models handle JSON serialization and deserialization without
containing presentation logic.

### View

The view layer contains Flutter screens and reusable widgets.

Views observe ViewModel state through Provider and render the
appropriate interface for loading, success, empty, and error states.

User interactions invoke commands exposed by the ViewModels.

### ViewModel

The ViewModel layer manages application state, business logic,
and asynchronous operations.

- RecipeViewModel manages recipe discovery, categories, and searches.
- RecipeDetailViewModel manages detailed recipe information.
- CookbookViewModel manages saved recipes and local persistence.

ViewModels extend ChangeNotifier and expose immutable state objects
to the presentation layer.

### Service Layer

The service layer separates external data access from application
business logic.

- RecipeService communicates with TheMealDB REST API.
- StorageService manages persistent local recipe storage.

### Architecture Diagram

```mermaid
flowchart TD
    subgraph Views["View Layer"]
        H["HomeView"]
        S["SearchView"]
        C["CookbookView"]
        CR["CategoryRecipesView"]
        RD["RecipeDetailView"]
    end

    P["Provider / ChangeNotifier"]

    subgraph ViewModels["ViewModel Layer"]
        RVM["RecipeViewModel"]
        DVM["RecipeDetailViewModel"]
        CVM["CookbookViewModel"]
    end

    subgraph Services["Service Layer"]
        RS["RecipeService"]
        SS["StorageService"]
    end

    subgraph Models["Model Layer"]
        R["Recipe"]
        I["Ingredient"]
        CAT["Category"]
    end

    API["TheMealDB REST API"]
    DB["SharedPreferencesAsync"]

    Views -->|"User commands"| P
    P -->|"State updates"| Views

    P <-->|"Commands and notifications"| ViewModels

    RVM <-->|"Recipe requests"| RS
    DVM <-->|"Recipe details"| RS
    CVM <-->|"Complete recipe requests"| RS
    CVM <-->|"Load and save recipes"| SS

    RS <-->|"HTTP / JSON"| API
    SS <-->|"Persistent JSON"| DB

    ViewModels -.->|"Immutable data"| Models
    Services -.->|"Serialization"| Models
    Views -.->|"Render data"| Models

    classDef view fill:#285943,stroke:#285943,color:#FFFFFF
    classDef vm fill:#DDE8DE,stroke:#285943,color:#252B26
    classDef service fill:#FAF7F0,stroke:#B85C38,color:#252B26
    classDef external fill:#B85C38,stroke:#B85C38,color:#FFFFFF
    classDef model fill:#DDE8DE,stroke:#285943,color:#252B26

    class H,S,C,CR,RD view
    class RVM,DVM,CVM,P vm
    class RS,SS service
    class API,DB external
    class R,I,CAT model
```

### Data Flow

1. The user interacts with a screen or reusable widget.
2. The View invokes a command exposed by the appropriate ViewModel.
3. The ViewModel updates its state and initiates asynchronous
   operations through the service layer when necessary.
4. The service retrieves recipe information from TheMealDB or
   reads and writes saved recipes using SharedPreferencesAsync.
5. The ViewModel receives the result and publishes an updated
   immutable state.
6. Provider notifies dependent widgets, allowing the interface
   to rebuild automatically.

This separation of responsibilities improves maintainability,
testability, and scalability while keeping business logic
independent of presentation code.

## API Integration

Cookbook uses TheMealDB, a public recipe database that provides
recipe information through a REST API.

Website: https://www.themealdb.com/

API documentation: https://www.themealdb.com/api.php

Base URL:

    https://www.themealdb.com/api/json/v1/1/

The application uses the following API endpoints:

| Endpoint | Purpose |
| --- | --- |
| random.php | Retrieve a featured recipe |
| categories.php | Retrieve recipe categories |
| search.php?s= | Search recipes by name |
| filter.php?i= | Search recipes by ingredient |
| filter.php?c= | Retrieve recipes by category |
| lookup.php?i= | Retrieve complete recipe details |

The application uses TheMealDB's educational development API key.

When an API response contains only basic recipe information,
Cookbook retrieves complete recipe details before saving the recipe
to local storage.

## Asynchronous Programming

Cookbook uses asynchronous programming to perform network requests
and storage operations without blocking the user interface.

The application implements:

- Futures and async/await for asynchronous operations.
- Flutter's compute() function for JSON decoding.
- Loading indicators during data retrieval.
- Error handling and retry controls.
- Empty states for unavailable search results.
- Request tracking to prevent outdated search responses from
  replacing newer results.
- Save-operation guards to prevent concurrent cookbook modifications.

On native platforms, compute() can perform JSON decoding in a
separate isolate. On Flutter Web, compute() executes on the
current event loop.

## Local Storage

Cookbook uses SharedPreferencesAsync to persist saved recipes.

Recipe objects are serialized into JSON before being written to
local storage and deserialized when the application loads.

Complete recipe information is saved, including ingredients and
cooking instructions. This allows saved recipe details to remain
available without another API request.

Recipe images are retrieved from remote URLs and may require
an internet connection.

## User Interface and Accessibility

Cookbook uses Material Design 3 with a custom cooking-inspired
color palette.

| Color | Hexadecimal |
| --- | --- |
| Forest Green | #285943 |
| Terracotta | #B85C38 |
| Cream | #FAF7F0 |
| Sage Green | #DDE8DE |
| Dark Text | #252B26 |

The interface includes:

- Consistent application-wide theming.
- Responsive card layouts.
- Scrollable content.
- Semantic labels for recipe images.
- Accessible bookmark alternatives to swipe gestures.
- Loading, error, and empty state components.
- Custom application icons.
- Branded launch screens.

## Screenshots

The following screenshots demonstrate Cookbook running natively
on an iPhone 18 Pro simulator.

| Discover | Search |
| :---: | :---: |
| <img src="docs/screenshots/discover.png" width="280" alt="Discover screen"> | <img src="docs/screenshots/search.png" width="280" alt="Recipe search screen"> |
| Featured recipes and category browsing | Recipe search by name and ingredient |

| Recipe Details | My Cookbook |
| :---: | :---: |
| <img src="docs/screenshots/recipe_details.png" width="280" alt="Recipe details screen"> | <img src="docs/screenshots/my_cookbook.png" width="280" alt="Saved cookbook screen"> |
| Ingredients and cooking instructions | Personal saved recipe collection |

## Project Structure

    cookbook/
    ├── assets/
    │   └── images/
    │       ├── app_icon.png
    │       ├── app_icon_foreground.png
    │       └── splash_logo.png
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   │   ├── category.dart
    │   │   └── recipe.dart
    │   ├── services/
    │   │   ├── recipe_service.dart
    │   │   └── storage_service.dart
    │   ├── viewmodels/
    │   │   ├── cookbook_viewmodel.dart
    │   │   ├── recipe_detail_viewmodel.dart
    │   │   └── recipe_viewmodel.dart
    │   ├── views/
    │   │   ├── home_view.dart
    │   │   ├── search_view.dart
    │   │   ├── cookbook_view.dart
    │   │   ├── category_recipes_view.dart
    │   │   └── recipe_detail_view.dart
    │   ├── widgets/
    │   │   ├── category_card.dart
    │   │   ├── recipe_card.dart
    │   │   ├── swipeable_recipe_card.dart
    │   │   └── state_widgets.dart
    │   └── theme/
    │       └── app_theme.dart
    ├── test/
    │   ├── widget_test.dart
    │   └── cookbook_viewmodel_test.dart
    ├── android/
    ├── ios/
    ├── web/
    ├── pubspec.yaml
    └── README.md

## Dependencies

| Package | Purpose |
| --- | --- |
| provider | State management and dependency injection |
| http | REST API communication |
| shared_preferences | Persistent local storage |
| cupertino_icons | Additional platform-style icons |
| flutter_launcher_icons | Application icon generation |
| flutter_native_splash | Native launch screen generation |
| flutter_test | Automated application testing |
| flutter_lints | Dart and Flutter code analysis |

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK compatible with the pubspec.yaml SDK constraint
- A supported development environment
- An Android device, iOS device, emulator, simulator, or Chrome
- Internet access for recipe discovery and search

### Installation

Clone the repository:

    git clone https://github.com/mrh121/cookbook.git

Navigate to the project directory:

    cd cookbook

Install dependencies:

    flutter pub get

List available devices:

    flutter devices

Run the application:

    flutter run

To run the web version in Chrome:

    flutter run -d chrome

### Building the Application

Android:

    flutter build apk

iOS simulator:

    flutter build ios --simulator

Web:

    flutter build web

Platform-specific builds require the corresponding development
tools and SDKs.

### Regenerating Application Branding

If the branding assets are modified, regenerate the application
icons and launch screens using:

    dart run flutter_launcher_icons
    dart run flutter_native_splash:create

## Automated Testing

Cookbook includes eight automated tests covering application
navigation, search behavior, and cookbook business logic.

### Widget Tests

| Test | Result |
| --- | --- |
| Bottom navigation between application screens | Passed |
| Recipe search empty results state | Passed |
| Empty cookbook state | Passed |

### ViewModel Unit Tests

| Test | Result |
| --- | --- |
| Initial empty cookbook loading | Passed |
| Adding a recipe | Passed |
| Duplicate recipe prevention | Passed |
| Removing a recipe | Passed |
| Loading saved recipes | Passed |

The tests use fake services and in-memory storage to avoid
dependencies on live network requests or platform storage.

Run all automated tests:

    flutter test

Expected result:

    +8: All tests passed!

Run static analysis:

    flutter analyze

Format the source code:

    dart format lib test

## Future Improvements

Potential future enhancements include:

- Meal planning and calendar integration.
- Shopping list generation from recipe ingredients.
- Nutritional information.
- Additional dietary filters.
- User accounts and cloud synchronization.
- Persistent offline image caching.
- Expanded automated test coverage.

## Credits

- Recipe data and recipe photography: TheMealDB.
- Application framework: Flutter and Dart.
- Interface components: Material Design.

## Repository

https://github.com/mrh121/cookbook
