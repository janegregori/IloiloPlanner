import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iloilo_planner/create_account_screen.dart';
import 'package:iloilo_planner/edit_profile_screen.dart';
import 'package:iloilo_planner/home_screen.dart';
import 'package:iloilo_planner/local_auth.dart';
import 'package:iloilo_planner/login_screen.dart';
import 'package:iloilo_planner/notification_screen.dart';
import 'package:iloilo_planner/planner_screen.dart';
import 'package:iloilo_planner/profile_screen.dart';
import 'package:iloilo_planner/schedule_trip_screen.dart';
import 'package:iloilo_planner/search_screen.dart';
import 'package:iloilo_planner/scheduled_trip.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _testEmail = 'tester@example.com';
const _testLocation =
    'Diversion Road, Mandurriao, Iloilo City, Western Visayas, Philippines';

final _testStorage = InMemorySharedPreferencesAsync.withData({
  'iloilo.session.v1.email': _testEmail,
  'iloilo.scheduledTrips.v2.$_testEmail': jsonEncode([
    {
      'id': 'mobile-trip',
      'destination': 'Iloilo River Esplanade',
      'location': _testLocation,
      'dateTime': '2026-11-21T13:00:00.000',
      'createdAt': '2026-11-20T10:00:00.000',
    },
  ]),
});

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = _testStorage;
  });

  testWidgets('main screens fit a narrow mobile viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <Widget>[
      const HomeScreen(),
      const SearchScreen(),
      const PlannerScreen(),
      const ProfileScreen(),
      const LoginScreen(),
      const CreateAccountScreen(),
      const NotificationScreen(),
      ScheduleTripScreen(
        destination: 'Iloilo River Esplanade',
        location:
            'Diversion Road, Mandurriao, Iloilo City, Western Visayas, Philippines',
        existingTrip: ScheduledTrip(
          id: 'mobile-test',
          destination: 'Iloilo River Esplanade',
          location:
              'Diversion Road, Mandurriao, Iloilo City, Western Visayas, Philippines',
          dateTime: DateTime(2026, 11, 21, 13),
        ),
      ),
      const EditProfileScreen(
        profile: UserProfile(email: 'tester@example.com', username: 'Tester'),
      ),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(MaterialApp(home: screen));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$screen overflowed');
    }
  });

  testWidgets('search result cards fit a narrow mobile viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    await tester.enterText(find.byType(TextField), 'Mandurriao');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final longPlaceName = find.text('Iloilo River Esplanade');
    await tester.scrollUntilVisible(
      longPlaceName,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Iloilo River Esplanade'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search empty state renders on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Search for tourist spot in Iloilo\nor use filters to discover places.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('planner shows full trip details on a narrow mobile viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: PlannerScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Iloilo River Esplanade'), findsOneWidget);
    final locationParagraph = tester.renderObject<RenderParagraph>(
      find.text(_testLocation),
    );
    expect(locationParagraph.didExceedMaxLines, isFalse);
    expect(locationParagraph.size.height, greaterThan(14));
    expect(tester.takeException(), isNull);
  });
}
