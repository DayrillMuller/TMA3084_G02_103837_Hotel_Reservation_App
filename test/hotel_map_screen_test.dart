import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/screens/hotel_map_screen.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<void> pumpMap(
  WidgetTester tester, {
  required FakeHotelRepository repo,
  required FakeLocationService locationService,
}) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: HotelMapScreen(
        repository: repo,
        locationService: locationService,
        tileProvider: FakeTileProvider(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('map opens centred on FCSIT with control buttons and tooltips',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(
        status: LocationStatus.granted,
        latitude: 1.46829,
        longitude: 110.42905,
      ),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    final mapWidget = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(mapWidget.options.initialCenter, HotelMapScreen.fcsitCenter);
    expect(find.byTooltip('Center map on FCSIT, UNIMAS'), findsOneWidget);
    expect(find.byTooltip('Zoom in on the map'), findsOneWidget);
    expect(find.byTooltip('Zoom out on the map'), findsOneWidget);
    expect(find.byTooltip('Rotate map 45 degrees clockwise'), findsOneWidget);
    expect(
      find.byTooltip('Find my GPS location and nearest hotel'),
      findsOneWidget,
    );
  });

  testWidgets('renders Firestore hotel markers and selects hotel on tap',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(status: LocationStatus.denied),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    expect(find.text('Aurelia Grand Samarahan'), findsOneWidget);
    await tester.tap(find.text('Aurelia Grand Samarahan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Selected: Aurelia Grand Samarahan — RM 180/night'),
      findsOneWidget,
    );
  });

  testWidgets('map camera buttons (FCSIT, zoom, rotate) respond without error',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(status: LocationStatus.denied),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    await tester.tap(find.byKey(const ValueKey('btn_zoom_in')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('btn_zoom_out')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('btn_rotate')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('btn_center_fcsit')));
    await tester.pump();

    expect(find.byType(FlutterMap), findsOneWidget);
  });

  testWidgets('Locate me displays Nearest hotel banner when GPS is granted',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(
        status: LocationStatus.granted,
        latitude: 1.46829,
        longitude: 110.42905,
      ),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    await tester.tap(find.byKey(const ValueKey('btn_locate_me')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nearest_hotel_banner')), findsOneWidget);
    expect(
      find.textContaining('Nearest hotel: Aurelia Grand Samarahan'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Locate me shows denied permission message while keeping hotel list usable',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(status: LocationStatus.denied),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    await tester.tap(find.byKey(const ValueKey('btn_locate_me')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('location_denied_banner')), findsOneWidget);
    expect(
      find.textContaining('Location permission is denied.'),
      findsOneWidget,
    );
    // Hotel list remains usable even when location is denied
    await tester.tap(find.text('UNIMAS Lakeview Lodge'));
    await tester.pumpAndSettle();
    expect(
      find.text('Selected: UNIMAS Lakeview Lodge — RM 260/night'),
      findsOneWidget,
    );
  });

  testWidgets('Locate me shows message when permission is permanently denied',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(status: LocationStatus.deniedForever),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    await tester.tap(find.byKey(const ValueKey('btn_locate_me')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Location permission is permanently denied.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Dismiss message'));
    await tester.pump();
    expect(find.byKey(const ValueKey('location_denied_banner')), findsNothing);
  });

  testWidgets('Locate me shows message when GPS location service is disabled',
      (tester) async {
    final repo = FakeHotelRepository();
    final loc = FakeLocationService(
      const LocationResult(status: LocationStatus.serviceDisabled),
    );
    addTearDown(repo.dispose);

    await pumpMap(tester, repo: repo, locationService: loc);

    await tester.tap(find.byKey(const ValueKey('btn_locate_me')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Location services are turned off.'),
      findsOneWidget,
    );
  });
}
