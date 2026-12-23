import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_agriculture_ui/main.dart';

void main() {
  testWidgets('onboarding lalu masuk ke Lahan dan Jadwal', (tester) async {
    tester.view.physicalSize = const Size(1400, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const TaniPintarApp());
    expect(find.text('Mulai pantau lahan'), findsOneWidget);

    await tester.tap(find.text('Mulai pantau lahan'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Lahan Saya'), findsOneWidget);
    expect(find.textContaining('Petak B2'), findsWidgets);

    await tester.tap(find.byIcon(Icons.event_note_outlined));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Sebaran tanaman'), findsOneWidget);
  });
}
