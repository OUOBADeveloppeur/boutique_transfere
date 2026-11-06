import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:registre_transfere/main.dart';
import 'package:registre_transfere/providers/app_provider.dart';

void main() {
  testWidgets('App launches humanized LoginScreen with operators',
      (WidgetTester tester) async {
    await initializeDateFormatting('fr_FR', null);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppProvider()),
        ],
        child: const MultiTransferApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Orange Money'), findsOneWidget);
    expect(find.text('Moov Money'), findsOneWidget);
    expect(find.text('Telecel Money'), findsOneWidget);
    expect(find.text('Ouvrir ma session'), findsOneWidget);
  });
}
