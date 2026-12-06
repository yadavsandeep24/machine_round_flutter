# Machine Round Flutter: `practice/api-ui`

**Problem:** "Integrate this API and build the UI." Products from `https://dummyjson.com/products`: a list with loading, error + Retry, empty and success states, pull-to-refresh, and a detail screen with an image gallery. Built from `01-minimal`.

**Pattern: MVVM with plain `ChangeNotifier` + `ListenableBuilder`.** No Provider, Riverpod or Bloc in the feature, so there is nothing extra to install in the round. This is the shape the Flutter team's architecture guide recommends.

```
lib/features/products/
  domain/product.dart                 Equatable model, defensive fromJson (num -> double, null-safe)
  domain/product_repository.dart      interface the view models depend on
  data/product_api.dart               Dio calls only (unwraps { products: [...] })
  data/product_repository_impl.dart   wraps every call in safeCall -> Result<T>
  products_module.dart                get_it registrations, named Dio for the dummyjson base URL
  presentation/
    list/products_viewmodel.dart      sealed ProductsUiState, load / refresh, in-flight guard
    list/products_page.dart           Page (owns VM lifecycle) + View (stateless, testable)
    detail/product_detail_viewmodel.dart  shows go_router `extra` instantly, fetches by id on deep link
    detail/product_detail_page.dart
    widgets/product_widgets.dart      ProductImage (placeholder + error fallback), PriceText, RatingRow
```

## Talking points
- **Sealed UI state + `switch`:** the compiler refuses to build if loading, error or success is not handled. Empty is a `when` guard on success.
- **Page / View split:** the Page creates the view model from get_it and disposes it; the View takes the view model, so widget tests pump it with a fake repository.
- **Refresh vs load:** `load()` shows the full-screen spinner; `refresh()` keeps the list and returns the error for a SnackBar, so a flaky network never wipes the screen.
- **Guards:** a second `load()` while one is running is ignored (double-tap on Retry); no `notifyListeners()` after `dispose()` (screen closed mid-request).
- **Errors:** widgets only see `AppException.userMessage`; Dio never leaks past the data layer.
- **Deep links:** `/products/:id` uses `int.tryParse`; invalid ids show an empty state; with no `extra` the detail fetches by id.
- **Rebuilds:** `ListenableBuilder` rebuilds only the body; list rows have `ValueKey(id)`; images decode at display size (`cacheWidth`).
- **Next with more time:** pagination (`skip`/`limit`/`total`), search (`/products/search?q=`), caching, `Command` objects for per-action loading.

## Practise it yourself
```bash
git checkout 01-minimal && git checkout -b my-api-ui-attempt   # aim: working list with all 4 states in 30 min
git diff 01-minimal..practice/api-ui -- lib                    # compare with this reference
```

## Tests
`test/features/products/`: model parsing, list and detail view model tests (success, failure, retry, refresh keeps data, in-flight guard, dispose mid-request), and widget tests for spinner -> list, error -> Retry, and empty.

## Core (from `01-minimal`)

Core infrastructure with no features. Start a round from here when the interviewer lets you bring a skeleton.

```
lib/
  main.dart                 binding, BlocObserver, DI, runApp
  app.dart                  MaterialApp.router (router injectable for tests)
  ui/theme.dart             Material 3 light/dark
  core/
    error/app_exception.dart    sealed AppException + userMessage
    result/result.dart          sealed Result<T> (Success / Failure), fold, map
    network/dio_client.dart     Dio with timeouts and debug logging
    network/safe_call.dart      safeCall(): any error -> typed AppException
    storage/key_value_store.dart KeyValueStore (SharedPrefs + InMemory for tests)
    bloc/transformers.dart      debounceRestartable (debounce + switchMap), dropWhileBusy
    bloc/app_bloc_observer.dart logs bloc errors
    ui/view_status.dart         initial / loading / success / failure
    ui/widgets/state_views.dart LoadingView, ErrorView(retry), EmptyView, LoadMoreFooter
    di/injector.dart            get_it registrations
    router/app_router.dart      go_router shell
```

## Why these choices (be ready to defend them)

- **Sealed `AppException` + `Result<T>`:** repositories never throw. The UI does an exhaustive `switch`, and the compiler tells you when a new error type is not handled. Widgets never import Dio.
- **`safeCall` lives in the data layer.** Interceptor errors that carry an `AppException` (for example a failed token refresh) are unwrapped.
- **`KeyValueStore` interface:** tests use `InMemoryStore`; swapping SharedPreferences for Hive/drift touches one file.
- **Bloc event transformers:** `debounceRestartable` is `debounce` + `restartable()` (switchMap): a new query cancels the previous handler, so a slow old response can never overwrite a newer one.
- **get_it** over Provider for DI: no `BuildContext` needed in repositories, trivial to override in tests (`sl.reset()`).

Next: `git checkout 02-posts-list`.
