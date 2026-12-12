import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injector.dart';
import 'core/router/app_router.dart';
import 'features/favorites/favorites_cubit.dart';
import 'features/theme/theme_cubit.dart';
import 'ui/theme.dart';

class App extends StatefulWidget {
  const App({super.key, this.router, this.themeCubit});

  /// Tests can inject a router and theme cubit; production builds its own.
  final GoRouter? router;
  final ThemeCubit? themeCubit;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = widget.router ?? buildRouter();

  @override
  Widget build(BuildContext context) {
    // App-wide blocs live above the router so every route shares them.
    // BlocProvider is lazy: the cubit is created on first read.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<FavoritesCubit>()),
        // Not lazy: the first frame needs the saved theme.
        BlocProvider(create: (_) => widget.themeCubit ?? sl<ThemeCubit>(), lazy: false),
      ],
      child: BlocBuilder<ThemeCubit, ThemeSettings>(
        builder: (context, settings) => MaterialApp.router(
          title: 'Machine Round',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light, seed: settings.seed),
          darkTheme: buildTheme(Brightness.dark, seed: settings.seed),
          themeMode: settings.mode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
