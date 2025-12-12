import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hive_farmer_app/screens/add_farmer_screen.dart';
import 'package:flutter_hive_farmer_app/screens/home_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Hive.initFlutter();
    await Hive.openBox('farmersBox');
  });

  tearDownAll(() async {
    await Hive.box('farmersBox').clear();
    await Hive.close();
  });

  testWidgets('HomeScreen displays farmers list', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: HomeScreen()));

    expect(find.text('Farmers List'), findsOneWidget);
  });

  testWidgets('AddFarmerScreen allows adding a farmer', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: AddFarmerScreen()));

    await tester.enterText(find.byKey(Key('nameField')), 'John Doe');
    await tester.enterText(find.byKey(Key('phoneField')), '1234567890');
    await tester.enterText(find.byKey(Key('villageField')), 'Green Village');
    await tester.enterText(find.byKey(Key('cropField')), 'Corn');
    await tester.enterText(find.byKey(Key('areaField')), '5');
    
    await tester.tap(find.byKey(Key('submitButton')));
    await tester.pumpAndSettle();

    expect(find.text('Farmer added successfully!'), findsOneWidget);
  });
}