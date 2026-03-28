# Rick and Morty Character Explorer

A production-ready Flutter application built using **Clean Architecture** and **Cubit (flutter_bloc)**. This app consumes the Rick and Morty API, featuring infinite scrolling, offline-first behavior, local favorites, and a robust local editing system that overrides API data without mutating the backend.

## 🚀 Features

- **Infinite Scrolling Pagination**: Seamlessly load characters as you scroll.
- **Offline-First Architecture**: Caches API responses locally. Works without an internet connection.
- **Favorites System**: Persistently save your favorite characters.
- **Local Editing (Overrides)**: Edit character details locally. Edits persist across app restarts and override API data in both list and detail views.
- **Reset to API Data**: One-tap restore to discard local edits and revert to the original API data.
- **Smart Rate Limit Handling**: Built-in interceptors to gracefully handle HTTP 429 Too Many Requests with exponential backoff.

---

## 🏗️ Architecture & State Management

### **Clean Architecture**
The app strictly follows Clean Architecture principles, separated into three main layers:
1. **Domain Layer**: Contains the core business logic (Entities and Use Cases). Completely independent of any framework or external libraries.
2. **Data Layer**: Contains Repositories, Models, and Data Sources (Local/Remote). Handles merging remote API data with local Hive overrrides.
3. **Presentation Layer**: Contains the UI and State Management (Cubits).

### **State Management: Cubit (flutter_bloc)**
**Why Cubit?**
- **Simplicity & Predictability**: Cubit maintains a single stream of state, making the UI highly predictable and easy to test.
- **Separation of Concerns**: UI widgets only listen to state changes, while Cubits handle the logic of triggering use cases and catching errors.
- **Pattern Matching**: Implemented the "single state class with enum status" pattern (e.g., `CharacterListStatus.loading`). This eliminates complex type-checking (`is CharacterListLoaded`) in the UI, resulting in cleaner, safer `BlocBuilder` implementations.

---

## 💾 Storage Approach

### **Local Storage: Hive**
**Why Hive?**
- **Speed**: Hive is a lightweight, blazing-fast, NoSQL key-value database written in pure Dart. It outperforms SQLite and SharedPreferences for simple object storage.
- **Synchronous Reads**: Hive's synchronous read capabilities (`box.get()`) allow us to instantly merge local overrides and favorite statuses into the API response models inline, without complex asynchronous streaming or nested futures.

**Data Handling Strategy**:
We use three distinct Hive boxes to manage data independently:
1. `characters_cache`: Stores raw paginated API responses for offline support. Appends new pages accumulatively.
2. `character_overrides`: Stores user-edited character data. If an override exists here, it intercepts and replaces the API data at the Repository layer (`fromJson` mapping).
3. `character_favorites`: Stores a simple boolean flag (`true`) mapped to the character ID.

When the repository fetches data (either from API or `characters_cache`), it maps the raw JSON into domain `Character` entities by actively intercepting the stream and applying `overrides` and `favorites` from Hive synchronously.

---

## 🛠️ Setup Instructions

### Prerequisites
- Flutter SDK (latest stable)
- Dart SDK

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd rick_and_morty_explorer
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run Code Generation**
   The project uses `injectable`, `freezed`, and `hive_generator`. Before running the app, ensure all generated files are up to date:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the App**
   ```bash
   flutter run
   ```

---

## ⚠️ Known Limitations
- **Search & Filter**: Search and advanced filtering (by status/species) are not currently implemented.
- **Large Cache Scaling**: While Hive is fast, caching thousands of characters indefinitely might eventually impact initialization time. Future iterations should implement a Least Recently Used (LRU) cache eviction policy.

---

## 📹 Walkthrough Video
*(Insert your YouTube link here explaining the app flow, architecture, and demonstrating the offline/override features)*

---
*Built as a technical assignment demonstrating scalable Flutter patterns.*
