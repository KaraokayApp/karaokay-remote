import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:remote/viewmodels/queue_viewmodel.dart';
import 'package:remote/views/queue/queue_view.dart';

void main() {
  testWidgets('QueueView toggles between Queue and Browse and adds selected song',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => QueueViewModel(),
        child: const MaterialApp(home: QueueView()),
      ),
    );

    // Wait for initial fetchQueueItems() delay (300ms)
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.text('Karaoke Queue'), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Bohemian Rhapsody (Karaoke Version)'), findsOneWidget);

    // Tap the blue Browse button
    await tester.tap(find.text('Browse'));
    await tester.pump();
    expect(find.text('Queue'), findsOneWidget);

    // Wait for fetchSongs() delay (300ms)
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Browse Songs'), findsOneWidget);
    expect(find.text('Hello - Adele (Karaoke with Lyrics)'), findsOneWidget);

    // Select a song from Browse to add to Queue
    await tester.tap(find.text('Hello - Adele (Karaoke with Lyrics)'));
    await tester.pump();

    expect(
      find.text('Added "Hello - Adele (Karaoke with Lyrics)" to queue'),
      findsOneWidget,
    );

    // Toggle back to Queue
    await tester.tap(find.text('Queue'));
    await tester.pumpAndSettle();

    expect(find.text('Karaoke Queue'), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Hello - Adele (Karaoke with Lyrics)'), findsOneWidget);
  });
}
