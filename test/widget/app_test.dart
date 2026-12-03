import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/data/study_store.dart';
import 'package:brierly/features/app.dart';

void main() {
  testWidgets('every page opens on the sample and says what is sample', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BrierlyApp(store: StudyStore.sample()));

    expect(find.text('Notes'), findsWidgets);
    expect(find.text('Calls and the stack'), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Stack frames'), findsOneWidget);
    expect(find.textContaining('Sample'), findsWidgets);

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Which call\'s frame is popped first?'), findsOneWidget);

    await tester.tap(find.text('Calibration'));
    await tester.pumpAndSettle();
    expect(find.textContaining('40 answers'), findsOneWidget);
  });

  testWidgets('answering records an attempt and shows the cited passage', (
    tester,
  ) async {
    final store = StudyStore.sample();
    await tester.pumpWidget(BrierlyApp(store: store));
    await tester.tap(find.text('Practice').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('The oldest'));
    await tester.pump();
    await tester.ensureVisible(find.text('Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();
    expect(store.attempts.length, 41);
    expect(find.textContaining('Not quite'), findsOneWidget);
    expect(find.textContaining('From your notes'), findsOneWidget);
  });
}
