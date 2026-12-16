import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/settings_controller.dart';
import '../ui/screens/home_screen.dart';
import 'app_navigator.dart';
import 'dependencies.dart';

class SurakshaApp extends StatelessWidget {
  const SurakshaApp({super.key, required this.deps});
  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDependencies>.value(value: deps),
        ChangeNotifierProvider.value(value: deps.settings),
        ChangeNotifierProvider.value(value: deps.contacts),
        ChangeNotifierProvider.value(value: deps.sos),
        ChangeNotifierProvider.value(value: deps.safeWalk),
        ChangeNotifierProvider.value(value: deps.shake),
        Provider.value(value: deps.locationPermission),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          navigatorKey: AppNavigator.key,
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
          theme: buildTheme(),
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
