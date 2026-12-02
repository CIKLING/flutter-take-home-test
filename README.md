# take_home_test_app

A Flutter take-home test project demonstrating Clean Architecture, state management with Provider, HTTP networking with the `http` package, and a full-featured product catalog UI.

## API

All product data is sourced from the **DummyJSON** public API:

- **List**: `GET https://dummyjson.com/products?limit=&skip=`
- **Search**: `GET https://dummyjson.com/products/search?q=&limit=&skip=`
- **Create**: `POST https://dummyjson.com/products/add`
- **Update**: `PUT https://dummyjson.com/products/{id}`
- **Delete**: `DELETE https://dummyjson.com/products/{id}`

> **Note**: CRUD operations are simulated — data is not persisted on the server. After each create/update/delete, the local in-memory list is updated manually so the UI reflects the change.

## Architecture

The project follows **Clean Architecture** with three layers:

| Layer | Location | Responsibility |
|---|---|---|
| **Domain** | `lib/features/product/domain/` | Pure business entities (`Product`, `ProductPage`), repository interface, use cases (`GetProducts`, `SearchProducts`, `CreateProduct`, `UpdateProduct`, `DeleteProduct`). No Flutter or `http` imports. |
| **Data** | `lib/features/product/data/` | Remote data source (`ProductRemoteDataSourceImpl`) using `http`, repository implementation (`ProductRepositoryImpl`), and `ProductModel` for JSON mapping. |
| **Presentation** | `lib/features/product/presentation/` | `ChangeNotifierProvider`-based state container (`ProductProvider`), UI pages (`ProductListPage`, `ProductFormPage`, `ProductDetailPage`), and reusable widgets (`ProductTile`, `SkeletonProductList`, `EmptyView`, `ErrorView`). |

Error handling converts `SocketException`, `TimeoutException`, `FormatException`, and non-2xx HTTP status codes into `AppException` with user-friendly messages (defined in `lib/core/error/exceptions.dart`).

## State Management

- **Provider** (`ChangeNotifier`) owns the app state: product list, pagination (`skip`, `hasMore`, `total`), search query, loading indicators, and CRUD status.
- `ProductProvider` exposes `loadInitial`, `refresh`, `search`, `loadMore`, `createProduct`, `updateProduct`, and `deleteProduct` methods.
- UI states supported: **Loading** (skeleton loader), **Empty** (icon + text), **Error** (message + Retry button), and **Success** (populated list with infinite scroll and pull-to-refresh).

## Features

### Required

- **List screen**: shows thumbnail, title, category, and price for each product.
- **Pull to Refresh**: `RefreshIndicator` resets `skip` to 0.
- **Infinite scroll / load more**: `ScrollController` triggers next page when near bottom; limit 20 per request; guard against double-fetch; small progress indicator at bottom while loading.
- **Search** with debounce (~500 ms): resets pagination on every new query.
- **CRUD + Form Validation**:
  - Single `ProductFormPage` for both create and edit.
  - `GlobalKey<FormState>` with validators:
    - Title: required, minimum 3 characters.
    - Description: required.
    - Category: required.
    - Price: required, must be a valid number > 0.
    - Thumbnail: required, must be a valid `http` or `https` URL.
  - Delete shows a confirmation dialog before removing.
  - Success/g failure Snackbar messages.
- **UI States**: Loading (skeleton loader), Empty (icon + text), Error (message + Retry). Applies to list, search, and CRUD operations.

### Bonus

- **Detail screen**: thumbnail, category chip, title, price, rating, stock, description.
- **Share** button using `share_plus` to share title, price, and description.
- **Skeleton loader** (`skeletonizer`) displayed while initial data loads.

## Folder Structure

```
lib/
├── core/error/exceptions.dart
├── features/product/
│   ├── data/{datasources,models,repositories}
│   ├── domain/{entities,repositories,usecases}
│   └── presentation/{providers,pages,widgets}
└── main.dart
```

## Dependencies

- `http` – HTTP requests (no Dio).
- `provider` – State management via `ChangeNotifier`.
- `share_plus` – Share functionality (detail screen).
- `skeletonizer` – Skeleton loading effect.

Also includes: `cupertino_icons`, `flutter_test`, `flutter_lints`.

## Getting Started

1. Ensure Flutter SDK and an emulator/device are ready.
2. Run `flutter pub get` to install dependencies.
3. Run the app:

   ```bash
   flutter run
   ```

   or build a release APK:

   ```bash
   flutter build apk --release
   ```

4. The app will open on the connected device/emulator showing the product list.

## Notes

- The JSON ↔ `ProductModel` mapping lives in `lib/features/product/data/models/product_model.dart`. The model extends the immutable `Product` entity and includes `fromJson`/`toJson` for HTTP serialization.
- Pagination uses `limit=20` and `skip`; the `hasMore` flag is computed from server‑returned `total` vs. locally fetched count.
- CRUD operations only simulate network calls; the local list is updated immediately after a successful response so the UI stays in sync.
- The AndroidManifest includes the required `<uses-permission android:name="android.permission.INTERNET"/>` at `android/app/src/main/AndroidManifest.xml`.
- All Dart code uses null safety; `const` constructors are used where appropriate; `flutter analyze` reports no warnings.
