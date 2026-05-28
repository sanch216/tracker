import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/model_transaction.dart';
import 'package:flutter_application_1/river_states/currency_provider.dart';
import 'package:flutter_application_1/river_states/local_sum_provider.dart';
import 'package:flutter_application_1/services/privacy_service.dart';
import 'package:flutter_application_1/services/theme_service.dart';
import 'package:flutter_application_1/session/app_session_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'enter_cubit/enter_auth_cubit.dart';
import 'package:flutter_application_1/services/settings_service.dart';
import 'package:flutter_application_1/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool darkTheme = await SettingsService.loadDarkTheme();
  bool screenshots = await SettingsService.loadScreenshotProtection();
  ThemeService.setTheme(darkTheme);
  await PrivacyService.setScreenshotProtection(screenshots);
  try {
    await Hive.initFlutter();
    Hive.registerAdapter(ModelTransactionAdapter());
    await Hive.openBox<Model_Transaction>('transactions');
    await Hive.openBox<Model_Transaction>('history');
    final appSessionCubit = AppSessionCubit();
    final enterAuthCubit = EnterAuthCubit();
    final routerConfig = AppRouter(appSessionCubit).router;
    runApp(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: enterAuthCubit),
          BlocProvider.value(value: appSessionCubit),
        ],
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LocalSumProvider()),
            ChangeNotifierProvider(create: (_) => CurrencyProvider()),
          ],
          child: MainApp(router: routerConfig),
        ),
      ),
    );
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(body: Center(child: Text("Error loading: $e"))),
      ),
    );
  }
}

class MainApp extends StatelessWidget {
  final GoRouter router;

  const MainApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeService.themeNotifier,
      builder: (context, ThemeMode mode, child) {
        return MaterialApp.router(
          themeMode: mode,
          theme: ThemeData.dark(),
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        );
      },
    );
  }
}
