// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter_test/flutter_test.dart';

import 'package:connectcreator/main.dart';

void main() {
  testWidgets('App launches and shows welcome screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ConnectCreatorApp());

    // Verify that the welcome screen text is present.
    expect(find.text('Connect TikTok Creators\nwith Brands'), findsOneWidget);
    expect(find.text('Join as Creator'), findsOneWidget);
    expect(find.text('Join as Sponsor'), findsOneWidget);
  });
}
