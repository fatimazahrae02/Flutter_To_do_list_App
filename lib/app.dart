import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';

import 'services/firebase_service.dart';
import 'services/local_cache_service.dart';
import 'repositories/auth_repository.dart';
import 'repositories/task_repository.dart';
import 'controllers/auth_controller.dart';
import 'controllers/task_controller.dart';
import 'controllers/settings_controller.dart';

class MyApp extends StatelessWidget {
  final LocalCacheService cache;
  const MyApp({super.key, required this.cache});

  @override
  Widget build(BuildContext context) {
    final firebase = FirebaseService();

    return MultiProvider(
      providers: [
        Provider.value(value: firebase),
        Provider.value(value: cache),

        Provider(create: (_) => AuthRepository(firebase)),
        Provider(create: (_) => TaskRepository(firebase)),

        ChangeNotifierProvider(create: (c) => AuthController(c.read<AuthRepository>())),
        ChangeNotifierProvider(create: (c) => TaskController(c.read<TaskRepository>())),
        ChangeNotifierProvider(create: (_) => SettingsController(cache)),
      ],
      child: Consumer<SettingsController>(
        builder: (_, settings, __) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            initialRoute: AppRouter.login,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
