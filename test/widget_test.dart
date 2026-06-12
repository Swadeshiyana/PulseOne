import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pulse_one/state/app_state.dart';
import 'package:pulse_one/ui/pulse_one_app.dart';

void main() {
  testWidgets('PulseOne renders splash', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const PulseOneApp(),
      ),
    );

    expect(find.text('PulseOne'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
