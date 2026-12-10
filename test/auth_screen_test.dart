import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/screens/auth_screen.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  testWidgets('AuthScreen validates empty email and password on Sign In',
      (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);

    await tester.pumpWidget(MaterialApp(home: AuthScreen(authService: auth)));
    await tester.tap(find.byKey(const ValueKey('auth_submit')));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('AuthScreen signs in and triggers callback', (tester) async {
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    AppUser? loggedIn;

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          authService: auth,
          onAuthenticated: (u) => loggedIn = u,
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_email')),
      'dayrill1901@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('auth_submit')));
    await tester.pumpAndSettle();

    expect(loggedIn?.email, 'dayrill1901@gmail.com');
  });

  testWidgets('AuthScreen displays error message on AuthException',
      (tester) async {
    final auth = FakeAuthService(
      error: AuthException('Email or password is incorrect.'),
    );
    addTearDown(auth.dispose);

    await tester.pumpWidget(MaterialApp(home: AuthScreen(authService: auth)));
    await tester.enterText(
      find.byKey(const ValueKey('auth_email')),
      'dayrill1901@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_password')),
      'wrongpass',
    );
    await tester.tap(find.byKey(const ValueKey('auth_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('AuthScreen switches to Sign Up and validates confirm password',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = FakeAuthService();
    addTearDown(auth.dispose);

    await tester.pumpWidget(MaterialApp(home: AuthScreen(authService: auth)));
    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(find.text('Create Guest Account'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('auth_email')),
      'dayrill1901@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_password')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_confirm_password')),
      'mismatch1',
    );
    await tester.tap(find.byKey(const ValueKey('auth_submit')));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('AuthScreen registers a new account when passwords match',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = FakeAuthService();
    addTearDown(auth.dispose);
    AppUser? created;

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          authService: auth,
          onAuthenticated: (u) => created = u,
        ),
      ),
    );
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('auth_email')),
      'dayrill1901@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_password')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_confirm_password')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('auth_submit')));
    await tester.pumpAndSettle();

    expect(created?.email, 'dayrill1901@gmail.com');
  });

  testWidgets('HotelReservationApp AuthGate routes signed-out to AuthScreen and signed-in to HomeShell',
      (tester) async {
    final auth = FakeAuthService();
    final repo = FakeHotelRepository();
    final ai = FakeAiService(answer: 'Hello from Gemini');
    final loc = FakeLocationService(
      const LocationResult(
        status: LocationStatus.granted,
        latitude: 1.46829,
        longitude: 110.42905,
      ),
    );
    addTearDown(() {
      auth.dispose();
      repo.dispose();
    });

    await tester.pumpWidget(
      HotelReservationApp(
        authService: auth,
        repository: repo,
        aiService: ai,
        locationService: loc,
      ),
    );
    expect(find.text('Welcome Back'), findsOneWidget);

    await auth.signIn('dayrill1901@gmail.com', 'secret123');
    await tester.pumpAndSettle();
    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('AI'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
  });
}
