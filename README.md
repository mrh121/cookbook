# Cookbook - Matthew Harvey

Cookbook is a Flutter mobile application that helps users discover, search, explore, and save recipes from around the world. The application combines TheMealDB API with persistent local storage to provide an interactive and personalized cooking experience.

## Features

- Discover a randomly selected featured recipe.
- Browse recipes by food category.
- Search recipes by name or ingredient.
- Receive a clear message when no results are found.
- Explore ingredient lists and measurements.
- Read cooking instructions.
- Save or remove recipes using bookmark controls.
- Save recipes between application sessions.

## Advanced Features

### Hero Animations

Cookbook uses Flutter's Hero widget to create animated transitions between recipe cards and recipe detail screens. When the user selects a recipe, its image transitions from the browsing interface into the detailed recipe view. Unique Hero tags distinguish recipes across different screens.

### Swipe Gestures

Cookbook implements swipe gestures using Flutter's Dismissible widget. The main gesture is to swipe right to save a recipe, and to swipe left to remove a saved recipe. Colored backgrounds indicate the intended action, while snackbars communicate successful and unsuccessful operations. These modifications are coordinated through the ViewModel to prevent overlapping save operations.

## Screenshots

The following screenshots demonstrate Cookbook running natively on an iPhone 18 Pro simulator.

| Discover | Search |
| :---: | :---: |
| <img src="docs/screenshots/discover.png" width="280" alt="Discover screen"> | <img src="docs/screenshots/search.png" width="280" alt="Recipe search screen"> |
| Featured recipes and category browsing | Recipe search by name and ingredient |

| Recipe Details | My Cookbook |
| :---: | :---: |
| <img src="docs/screenshots/recipe_details.png" width="280" alt="Recipe details screen"> | <img src="docs/screenshots/my_cookbook.png" width="280" alt="Saved cookbook screen"> |
| Ingredients and cooking instructions | Personal saved recipe collection |

## Application Architecture

Cookbook follows the Model-View-ViewModel (MVVM) architectural pattern using Provider for dependency injection and state management.

The model layer contains immutable data objects representing recipes, ingredients, and categories.

The view layer contains Flutter screens and reusable widgets.

The ViewModel layer manages application state, business logic, and asynchronous operations.

The service layer handles API communication as well as local storage.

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

## API and Local Storage

Cookbook uses TheMealDB, a public recipe database that provides
recipe information through a REST API.

API documentation: https://www.themealdb.com/api.php

Base URL:

    https://www.themealdb.com/api/json/v1/1/


Cookbook's saved recipes are serialized into JSON and persist locally using SharedPreferencesAsync, which allows users to retain their cookbook between application sessions.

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
- Dart SDK compatible with the pubspec.yaml
- A supported development space
- An iOS device, Android device, emulator, simulator, or Chrome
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

Each platform requires the corresponding development tools and SDKs.

## Automated Testing

Cookbook includes eight automated tests: three widget tests and five unit tests.

Run all automated tests:

    flutter test

Expected result:

    +8: All tests passed!

Run static analysis:

    flutter analyze

Format the source code:

    dart format lib test

