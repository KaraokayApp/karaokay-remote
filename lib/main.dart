import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'viewmodels/queue_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'views/main_navigation_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KaraokeRemoteApp());
}

class KaraokeRemoteApp extends StatelessWidget {
  const KaraokeRemoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QueueViewModel()),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: Consumer<SettingsViewModel>(
        builder: (context, settingsVm, child) {
          return MaterialApp(
            title: 'Karaoke Remote',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsVm.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const MainNavigationView(),
          );
        },
      ),
    );
  }
}
