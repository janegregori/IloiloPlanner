import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iloilo_planner/main.dart';

void main() {
  testWidgets('uses green for default Material accents', (tester) async {
    await tester.pumpWidget(const MyApp());

    final theme = tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;

    expect(theme.colorScheme.primary, const Color(0xFF406735));
    expect(theme.colorScheme.secondary, const Color(0xFF406735));
    expect(theme.progressIndicatorTheme.color, const Color(0xFF406735));
    expect(theme.textSelectionTheme.cursorColor, const Color(0xFF406735));
    expect(
      theme.textButtonTheme.style!.foregroundColor!.resolve({}),
      const Color(0xFF406735),
    );
    expect(theme.popupMenuTheme.textStyle!.color, const Color(0xFF406735));
  });
}
