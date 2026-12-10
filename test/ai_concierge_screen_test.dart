import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/screens/ai_concierge_screen.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<void> pumpAi(WidgetTester tester, AiService service) async {
  await tester.pumpWidget(
    MaterialApp(home: AiConciergeScreen(service: service)),
  );
}

void main() {
  testWidgets('shows initial empty state prompt', (tester) async {
    await pumpAi(tester, FakeAiService(answer: 'Hi'));
    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('shows validation error when submitting empty question',
      (tester) async {
    await pumpAi(tester, FakeAiService(answer: 'Hi'));
    await tester.tap(find.byKey(const ValueKey('ai_ask_button')));
    await tester.pump();
    expect(
      find.text('Please enter a question for the AI Concierge.'),
      findsOneWidget,
    );
  });

  testWidgets('displays Gemini answer on success', (tester) async {
    await pumpAi(
      tester,
      FakeAiService(answer: 'The Family Room fits 4 guests at RM 260/night.'),
    );
    await tester.enterText(
      find.byKey(const ValueKey('ai_prompt_field')),
      'Which room fits 4 guests?',
    );
    await tester.tap(find.byKey(const ValueKey('ai_ask_button')));
    await tester.pumpAndSettle();

    expect(find.text('Gemini Concierge Answer'), findsOneWidget);
    expect(
      find.text('The Family Room fits 4 guests at RM 260/night.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping a suggestion chip sends prompt and renders answer',
      (tester) async {
    await pumpAi(
      tester,
      FakeAiService(answer: 'Buffet breakfast is RM 25 per guest.'),
    );
    await tester.tap(
      find.text('What is included with the buffet breakfast add-on?'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Buffet breakfast is RM 25 per guest.'),
      findsOneWidget,
    );
  });

  testWidgets('displays error state and retry button on AiException',
      (tester) async {
    await pumpAi(
      tester,
      FakeAiService(error: AiException('Timed out. Please try again.')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('ai_prompt_field')),
      'Hello',
    );
    await tester.tap(find.byKey(const ValueKey('ai_ask_button')));
    await tester.pumpAndSettle();

    expect(find.text('Timed out. Please try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('retries automatically on RateLimitException and succeeds',
      (tester) async {
    final service = FakeAiService(
      answer: 'Recovered after backoff!',
      error: RateLimitException(),
      failCount: 1,
    );
    await pumpAi(tester, service);
    await tester.enterText(
      find.byKey(const ValueKey('ai_prompt_field')),
      'Retry test',
    );
    await tester.tap(find.byKey(const ValueKey('ai_ask_button')));
    await tester.pumpAndSettle();

    expect(find.text('Recovered after backoff!'), findsOneWidget);
    expect(service.calls, 2);
  });
}
