import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:live_up/main.dart';
import 'package:live_up/providers/user_provider.dart';

void main() {
  testWidgets('App launches without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UserProvider(),
        child: const LiveUpApp(),
      ),
    );
    // Verify the app renders some widget tree without throwing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
