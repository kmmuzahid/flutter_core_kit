import 'package:core_kit/core_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    coreKitInstance.navigatorKey = GlobalKey<NavigatorState>();
    coreKitInstance.inputConfig = const CkInputConfig();
  });

  Widget buildTestApp(Widget child) {
    return MaterialApp(
      navigatorKey: coreKitInstance.navigatorKey,
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }

  group('CkStateDropDown.getStates', () {
    test('returns all 50 US states + District of Columbia for all US country aliases', () {
      final stateDropDown = CkStateDropDown(
        countryName: 'United States of America',
        onChanged: (_) {},
      );

      for (final alias in [
        'United States of America',
        'United States',
        'US',
        'USA',
        ' us ',
      ]) {
        final states = stateDropDown.getStates(country: alias);
        expect(states.length, 51, reason: 'Failed for alias "$alias"');
        expect(states, contains('California'));
        expect(states, contains('Colorado'));
        expect(states, contains('New York'));
        expect(states, contains('Texas'));
        expect(states, contains('District of Columbia'));

        // Verify sorted alphabetically
        final sorted = List<String>.from(states)..sort();
        expect(states, equals(sorted));
      }
    });

    test('preserves non-US country states lookup', () {
      final stateDropDown = CkStateDropDown(
        countryName: 'Canada',
        onChanged: (_) {},
      );
      final states = stateDropDown.getStates(country: 'Canada');
      expect(states, isNotEmpty);
      expect(states, contains('Ontario'));
    });
  });

  group('CkCityDropDown.getTheCities', () {
    final cityDropDown = CkCityDropDown(
      selectedCountry: 'United States of America',
      selectedState: 'CO',
      onChange: (_) {},
    );

    test('includes both major cities and smaller US towns across states', () {
      expect(
        cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'Colorado',
        ),
        containsAll(['Denver', 'Basalt', 'Aspen']),
      );
      expect(
        cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'California',
        ),
        containsAll(['Los Angeles', 'Mountain View']),
      );
      expect(
        cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'New York',
        ),
        contains('New York'),
      );
      expect(
        cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'District of Columbia',
        ),
        contains('Washington'),
      );
      expect(
        cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'Hawaii',
        ),
        contains('Honolulu'),
      );
      expect(
        cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'Illinois',
        ),
        contains('Chicago'),
      );
    });

    test(
      'supports full state names, 2-letter abbreviations, and US aliases',
      () {
        final coFull = cityDropDown.getTheCities(
          country: 'United States of America',
          state: 'Colorado',
        );
        final coAbbr = cityDropDown.getTheCities(country: 'US', state: 'CO');
        final coLower = cityDropDown.getTheCities(country: 'usa', state: 'co');
        final coUnitedStates = cityDropDown.getTheCities(
          country: 'United States',
          state: 'Colorado',
        );

        expect(coAbbr, equals(coFull));
        expect(coLower, equals(coFull));
        expect(coUnitedStates, equals(coFull));

        final dcAbbr = cityDropDown.getTheCities(country: 'US', state: 'DC');
        expect(dcAbbr, contains('Washington'));
      },
    );

    test('large states have 1000+ deduplicated, sorted cities', () {
      for (final state in ['CA', 'TX', 'PA']) {
        final cities = cityDropDown.getTheCities(country: 'US', state: state);
        expect(cities.length, greaterThan(1000), reason: 'State $state');
        expect(
          cities.toSet().length,
          cities.length,
          reason: 'Deduplicated $state',
        );
        final sorted = List<String>.from(cities)..sort();
        expect(cities, equals(sorted), reason: 'Sorted $state');
      }
    });

    test('preserves non-US country city lookup', () {
      final cities = cityDropDown.getTheCities(
        country: 'Canada',
        state: 'Ontario',
      );
      expect(cities, isNotEmpty);
      expect(cities, contains('Toronto'));
    });
  });

  group('CkCityDropDown widget behavior', () {
    testWidgets(
      'unknown initalCity does NOT fall back to city.first and displays hint',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CkCityDropDown(
              selectedCountry: 'United States',
              selectedState: 'CO',
              initalCity: 'NonExistentTown',
              onChange: (_) {},
            ),
          ),
        );
        await tester.pump();

        expect(find.text('City'), findsOneWidget);
        expect(find.text('NonExistentTown'), findsNothing);
        final firstCoCity = CkCityDropDown(
          selectedCountry: 'US',
          selectedState: 'CO',
          onChange: (_) {},
        ).getTheCities(country: 'US', state: 'CO').first;
        expect(find.text(firstCoCity), findsNothing);
      },
    );

    testWidgets('includeInitialCityIfMissing displays unmatched initalCity', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          CkCityDropDown(
            selectedCountry: 'United States',
            selectedState: 'CO',
            initalCity: 'NonExistentTown',
            includeInitialCityIfMissing: true,
            onChange: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('NonExistentTown'), findsOneWidget);
    });

    testWidgets('extraCities merges custom town and matches initalCity', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          CkCityDropDown(
            selectedCountry: 'United States',
            selectedState: 'CO',
            initalCity: 'My Unincorporated Hamlet',
            extraCities: const ['My Unincorporated Hamlet'],
            onChange: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('My Unincorporated Hamlet'), findsOneWidget);
    });

    testWidgets('valid small-town initalCity Basalt in CO is displayed', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          CkCityDropDown(
            selectedCountry: 'United States',
            selectedState: 'CO',
            initalCity: 'Basalt',
            onChange: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Basalt'), findsOneWidget);
    });

    testWidgets(
      'searchable picker filters large state list (CA) and selects city',
      (tester) async {
        String? selectedCity;

        await tester.pumpWidget(
          buildTestApp(
            CkCityDropDown(
              selectedCountry: 'United States of America',
              selectedState: 'CA',
              onChange: (value) => selectedCity = value,
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.text('City'));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('Search city...'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Mountain View');
        await tester.pump();

        final listItem = find.descendant(
          of: find.byType(ListView),
          matching: find.text('Mountain View'),
        );
        expect(listItem, findsOneWidget);
        await tester.tap(listItem);
        await tester.pump(const Duration(milliseconds: 300));

        expect(selectedCity, 'Mountain View');
        expect(find.text('Mountain View'), findsOneWidget);
      },
    );

    testWidgets('searchable picker filters TX city list and selects Austin', (
      tester,
    ) async {
      String? selectedCity;

      await tester.pumpWidget(
        buildTestApp(
          CkCityDropDown(
            selectedCountry: 'US',
            selectedState: 'TX',
            onChange: (value) => selectedCity = value,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('City'));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(TextField), 'Austin');
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(
        find.descendant(
          of: find.byType(ListView),
          matching: find.text('Austin'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(selectedCity, 'Austin');
    });
  });
}
