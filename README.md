# Machine Round Flutter: `practice/api-ui`

**Problem:** "Integrate this API and build the UI." The simplest version: products from `https://dummyjson.com/products`, a list with loading / error + Retry / empty / success, pull-to-refresh, and a detail screen. Built from `00-empty`: plain get_it for DI, no router or Result types. Aim to write this in about 30 minutes.

```
lib/
  main.dart                          setupLocator(), App -> ProductsScreen
  di/locator.dart                    get_it: Dio + ProductService (singletons), ProductsViewModel (factory)
  models/product.dart                fromJson (num -> double, null-safe)
  services/product_service.dart      Dio GET /products
  viewmodels/products_viewmodel.dart ChangeNotifier: products, isLoading, error, loadProducts()
  views/products_screen.dart         ListenableBuilder + the 4 states
  views/product_detail_screen.dart   Navigator.push with the product
test/products_test.dart              model, view model and widget tests with a fake service
```

**MVVM in one line:** the View listens to the ViewModel (`ListenableBuilder`), the ViewModel calls the Service, the Service talks to the API. The ViewModel never imports Flutter widgets, and the View never calls Dio.

**DI:** dependencies come in through constructors (`ProductsViewModel(service)`, `ProductService(dio)`); get_it only wires them up in one place. Tests either pass fakes to the constructor or register a fake in get_it.

**If you have extra time:** keep the list on screen when refresh fails (show a SnackBar), add search or pagination, or move to sealed UI states (see `01-minimal` and the other branches).

---

# Machine Round Flutter: `00-empty`

A blank Flutter app with every dependency already added, Material 3 theme (light and dark), and strict lints. This is what many interviewers hand you.

| Package | Why |
|---|---|
| `flutter_bloc`, `bloc_concurrency`, `stream_transform` | State management (Bloc and Cubit), event transformers for debounce and cancellation |
| `equatable` | Value equality for states and models |
| `dio` | HTTP, interceptors, cancel tokens |
| `get_it` | Service locator (DI) |
| `go_router` | Declarative routing with path params and redirects |
| `shared_preferences` | Simple local cache and token storage |
| `bloc_test`, `mocktail` | Bloc tests and mocks |

```bash
flutter pub get
flutter analyze
flutter test
```

Next step: `git checkout 01-minimal`.
