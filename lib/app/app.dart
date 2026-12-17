import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../core/ports.dart';
import '../l10n/app_localizations.dart';
import '../platform/walk_reminder.dart';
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
        Provider.value(value: deps.locationPermission),
        Provider<WalkReminder>.value(value: deps.walkReminder),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          navigatorKey: AppNavigator.key,
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
          theme: buildTheme(),
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) {
            // Keep the notification text in the app's current language.
            final l10n = AppLocalizations.of(context);
            deps.walkReminder.texts = WalkReminderTexts(
              title: l10n.walkReminderTitle,
              body: l10n.walkReminderBody,
            );
            return child ?? const SizedBox.shrink();
          },
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
