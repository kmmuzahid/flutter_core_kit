/*
 * @Author: Km Muzahid
 * @Date: 2026-01-05 12:53:28
 * @Email: km.muzahid@gmail.com
 */

import 'package:core_kit/city_state/ck_state_dropdown.dart';
import 'package:core_kit/city_state/state_data.dart';
import 'package:core_kit/city_state/us_cities_data.dart';
import 'package:core_kit/dropdown/ck_drop_down.dart';
import 'package:core_kit/text/ck_text.dart';
import 'package:core_kit/text_field/ck_text_field.dart';
import 'package:flutter_country_state/complied_cities.dart';
import 'package:material_ui/material_ui.dart';

/// A dropdown widget for selecting cities of a country and state.
///
/// [selectedState] accepts either full state name (e.g. `'California'`)
/// or state abbreviation (e.g. `'CA'`).
///
/// Example:
/// ```dart
/// CkCityDropDown(
///   selectedCountry: 'United States',
///   selectedState: 'CA', // Accepts state abbreviation ('CA') or full name ('California')
///   onChange: (city) {
///     print(city);
///   },
/// )
/// ```
class CkCityDropDown extends StatelessWidget {
  const CkCityDropDown({
    required this.onChange,
    super.key,
    required this.selectedState,
    required this.selectedCountry,
    this.initalCity,
    this.backgroundColor,
    this.fontStyle,
    this.hint = 'City',
    this.prefix,
    this.borderColor,
    this.textStyle,
    this.isRequired = false,
    this.isLoading = false,
    this.borderRadius = 8,
    this.enableInitalSelection = false,
    this.contentPadding,
    this.suffixIcon,
    this.menuBackgroundColor,
    this.nameBuilder,

    this.customAbbreviationMap,
    this.menuWidth,
    this.isSeparated = false,
    this.menuItemAlignment,
    this.itemPadding,
    this.menuElevation = 1.0,
    this.menuBorderColor,
    this.selectedItemBuilder,
    this.hintStyle,
    this.borderType = CkBorderType.outline,
    this.borderWidth = 1.2,
    this.dropDownType = CkDropDownType.menu,
    this.menuMaxHeight,
    this.enableSearch,
    this.searchHint = 'Search city...',
    this.includeInitialCityIfMissing = false,
    this.extraCities,
  });
  final String selectedState;
  final String selectedCountry;
  final String? initalCity;
  final FontStyle? fontStyle;
  final Color? backgroundColor;
  final Function(String value) onChange;
  final String hint;
  final Widget? prefix;
  final Color? borderColor;
  final TextStyle? textStyle;
  final bool isRequired;
  final bool isLoading;
  final double borderRadius;
  final bool enableInitalSelection;
  final EdgeInsets? contentPadding;
  final Widget? suffixIcon;
  final Color? menuBackgroundColor;
  final Map<String, String>? customAbbreviationMap;
  final dynamic Function(CkDropDownNameBuilderProperty<String> property)?
  nameBuilder;

  final Widget Function(String value)? selectedItemBuilder;
  final TextStyle? hintStyle;
  final CkBorderType borderType;
  final double borderWidth;
  final CkDropDownType dropDownType;
  final double? menuWidth;
  final bool isSeparated;
  final AlignmentGeometry? menuItemAlignment;
  final EdgeInsets? itemPadding;
  final double menuElevation;
  final Color? menuBorderColor;
  final double? menuMaxHeight;

  /// Whether to show a searchable picker dialog.
  /// When `null`, defaults to `true` if the city list has more than 20 items.
  final bool? enableSearch;

  /// Placeholder text shown in the search input when [enableSearch] is enabled.
  final String searchHint;

  /// When `true` and [initalCity] is not present in the dataset, appends
  /// [initalCity] to the list so it can still be displayed and selected.
  final bool includeInitialCityIfMissing;

  /// Optional additional city/town names to merge into the dropdown list.
  final List<String>? extraCities;

  @override
  Widget build(BuildContext context) {
    final baseCities = getTheCities(
      country: selectedCountry,
      state: selectedState,
    );

    final List<String> mergedCities;
    final hasExtra = extraCities != null && extraCities!.isNotEmpty;
    final shouldIncludeMissingInitial =
        includeInitialCityIfMissing &&
        initalCity != null &&
        initalCity!.trim().isNotEmpty;

    if (hasExtra || shouldIncludeMissingInitial) {
      final seen = <String>{};
      final combined = <String>[];
      void addCity(String raw) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) return;
        if (seen.add(trimmed.toLowerCase())) {
          combined.add(trimmed);
        }
      }

      for (final c in baseCities) {
        addCity(c);
      }
      if (hasExtra) {
        for (final c in extraCities!) {
          addCity(c);
        }
      }
      if (shouldIncludeMissingInitial) {
        addCity(initalCity!);
      }
      combined.sort();
      mergedCities = combined;
    } else {
      mergedCities = List<String>.from(baseCities)..sort();
    }

    final city = mergedCities.map((e) => MapEntry(e, e)).toList();

    MapEntry<String, String>? resolvedInitialCity;
    if (initalCity != null &&
        initalCity!.trim().isNotEmpty &&
        city.isNotEmpty) {
      final target = initalCity!.trim().toLowerCase();
      for (final entry in city) {
        if (entry.key.trim().toLowerCase() == target) {
          resolvedInitialCity = entry;
          break;
        }
      }
    }

    return CkDropDown<MapEntry<String, String>>(
      hint: hint,
      prefix: prefix,
      suffixIcon: suffixIcon,
      menuBackgroundColor: menuBackgroundColor,
      fontStyle: fontStyle,
      contentPadding: contentPadding,
      items: city,
      textStyle: textStyle,
      isLoading: isLoading,
      borderRadius: borderRadius,
      menuMaxHeight: menuMaxHeight,
      borderColor: borderColor,
      initalValue: resolvedInitialCity,
      enableInitalSelection: enableInitalSelection,
      enableSearch: enableSearch ?? city.length > 20,
      searchHint: searchHint,
      backgroundColor: backgroundColor,
      isRequired: isRequired,
      onChanged: (states) {
        onChange(states?.value ?? '');
      },

      selectedItemBuilder: (value) {
        if (selectedItemBuilder != null) {
          return selectedItemBuilder!(value.value);
        }
        return CkText(text: value.value);
      },
      dropDownType: dropDownType,
      menuWidth: menuWidth,
      isSeparated: isSeparated,
      menuItemAlignment: menuItemAlignment,
      itemPadding: itemPadding,
      menuElevation: menuElevation,
      menuBorderColor: menuBorderColor,
      nameBuilder: (state) {
        if (nameBuilder != null) {
          return nameBuilder?.call(
            CkDropDownNameBuilderProperty(
              item: state.item.value,
              isSelected: state.isSelected,
            ),
          );
        }
        return CkText(text: state.item.value);
      },
    );
  }

  List<String> getTheCities({required String country, required String state}) {
    if (country.trim().isEmpty || state.trim().isEmpty) {
      return [];
    }

    if (StateAbbreviations.isUnitedStates(country)) {
      final abbr = CkStateDropDown.getStateAbbreviation(
        country,
        state,
        customAbbreviationMap,
      );
      if (abbr != null) {
        return UsCitiesData.getCitiesForState(abbr);
      }
      return [];
    }

    List<Map<String, dynamic>>? selectedCountryData;
    final normalizedCountry = country.trim().toLowerCase();

    for (final countryData in allStatesWithCities) {
      if (countryData is Map<String, dynamic>) {
        if (countryData.containsKey(country)) {
          selectedCountryData = countryData[country];
          break;
        }
        for (final entry in countryData.entries) {
          if (entry.key.trim().toLowerCase() == normalizedCountry) {
            selectedCountryData = entry.value;
            break;
          }
        }
        if (selectedCountryData != null) break;
      }
    }

    if (selectedCountryData != null) {
      for (final stateData in selectedCountryData) {
        for (final stateEntry in stateData.entries) {
          final stateName = stateEntry.key;
          final stateAbbr = CkStateDropDown.getStateAbbreviation(
            country,
            stateName,
            customAbbreviationMap,
          );
          final searchState = state.trim().toLowerCase();
          if (stateName.trim().toLowerCase() == searchState ||
              (stateAbbr != null &&
                  stateAbbr.trim().toLowerCase() == searchState)) {
            return List<String>.from(stateEntry.value);
          }
        }
      }
    }
    return [];
  }
}
