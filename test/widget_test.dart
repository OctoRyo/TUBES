import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/table_monitoring/controllers/table_monitoring_controller.dart';
import 'package:tracko/features/table_monitoring/screens/table_list_screen.dart';

void main() {
  testWidgets('TableListScreen displays empty state in Indonesian', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TableMonitoringController(),
        child: const MaterialApp(
          locale: Locale('id', 'ID'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: TableListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daftar Meja'), findsOneWidget);
    expect(find.text('Belum ada area meja'), findsOneWidget);
  });
}
