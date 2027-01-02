import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tracko/core/theme/app_theme.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/customer_monitoring/controllers/customer_monitoring_controller.dart';
import 'package:tracko/features/customer_monitoring/screens/customer_monitor_screen.dart';
import 'package:tracko/features/customer_monitoring/widgets/app_navigation_shell.dart';
import 'package:tracko/features/table_monitoring/controllers/table_monitoring_controller.dart';
import 'package:tracko/features/table_monitoring/screens/table_monitor_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TableMonitoringController()),
        ChangeNotifierProvider(create: (_) => CustomerMonitoringController()),
      ],
      child: MaterialApp(
        title: 'Pantau Meja',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        locale: const Locale('id', 'ID'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AppNavigationShell(
          tableMonitorScreen: TableMonitorScreen(),
          customerMonitorScreen: CustomerMonitorScreen(),
        ),
      ),
    );
  }
}
