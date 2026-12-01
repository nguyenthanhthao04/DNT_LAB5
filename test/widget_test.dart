import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xylophone/main.dart';

void main() {
  testWidgets('Hiển thị 7 phím đàn với màu khác nhau', (tester) async {
    await tester.pumpWidget(const XylophoneApp());

    expect(find.text('Xylophone'), findsOneWidget);
    expect(find.byType(TextButton), findsNWidgets(7));
    expect(find.byType(Expanded), findsNWidgets(7));

    for (var i = 1; i <= 7; i++) {
      final button = tester.widget<TextButton>(find.byKey(ValueKey('key-$i')));
      final color = button.style!.backgroundColor!.resolve({});
      expect(color, kKeyColors[i - 1]);
    }
  });
}
