import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:iloilo_planner/profile_screen.dart';

void main() {
  testWidgets('renders profile and saved visited places', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferencesAsyncPlatform
        .instance = InMemorySharedPreferencesAsync.withData({
      'iloilo.session.v1.email': 'tester@example.com',
      'iloilo.account.v1.tester@example.com': jsonEncode({
        'email': 'tester@example.com',
        'username': 'Tester',
        'bio': '',
      }),
      'iloilo.visitedPlaces.v1.tester@example.com': jsonEncode([
        {
          'destination': 'Molo Church',
          'location': 'Molo, Iloilo City, Iloilo, Western Visayas, Philippines',
          'visitedAt': DateTime(2026, 11, 20).toIso8601String(),
        },
        {
          'destination': 'Iloilo River Esplanade',
          'location': 'Diversion Road, Mandurriao, Iloilo City',
          'visitedAt': DateTime(2026, 11, 19).toIso8601String(),
        },
      ]),
    });

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Tester'), findsOneWidget);
    expect(find.text('Molo Church'), findsOneWidget);
    expect(
      find.text('Molo, Iloilo City, Iloilo, Western Visayas, Philippines'),
      findsOneWidget,
    );
    expect(find.text('Iloilo River Esplanade'), findsOneWidget);

    final firstCardTitle = find.text('Molo Church');
    final secondCardTitle = find.text('Iloilo River Esplanade');
    expect(
      tester.getTopLeft(secondCardTitle).dx,
      greaterThan(tester.getTopLeft(firstCardTitle).dx),
    );
    final locationParagraph = tester.renderObject<RenderParagraph>(
      find.text('Molo, Iloilo City, Iloilo, Western Visayas, Philippines'),
    );
    expect(locationParagraph.didExceedMaxLines, isFalse);
    expect(locationParagraph.size.height, greaterThan(12));
    final visitedDate = MaterialLocalizations.of(
      tester.element(find.byType(ProfileScreen)),
    ).formatShortDate(DateTime(2026, 11, 20));
    expect(find.text('Visited $visitedDate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
