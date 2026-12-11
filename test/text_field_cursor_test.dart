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
      home: Scaffold(body: child),
    );
  }

  Future<void> insertInMiddle(
    WidgetTester tester,
    TextEditingController controller,
  ) async {
    await tester.tap(find.byType(TextField));
    await tester.pump();

    // Simulate inserting 'X' after 'Hello' (offset 5 -> 6) in 'Hello world'
    const newText = 'HelloX world';
    const expectedOffset = 6;

    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: expectedOffset),
      ),
    );
    await tester.pump();

    expect(controller.text, newText);
    expect(controller.selection, const TextSelection.collapsed(offset: expectedOffset));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  group('Cursor position preservation on mid-text insertion', () {
    testWidgets('CkTextField with maxLength preserves cursor in middle', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Hello world');

      await tester.pumpWidget(
        buildTestApp(
          CkTextField(
            controller: controller,
            validationType: CkValidationType.notRequired,
            maxLength: 50,
            enableCapitalization: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await insertInMiddle(tester, controller);
    });

    testWidgets('CkTextField with maxWords preserves cursor in middle', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Hello world');

      await tester.pumpWidget(
        buildTestApp(
          CkTextField(
            controller: controller,
            validationType: CkValidationType.notRequired,
            maxWords: 20,
            enableCapitalization: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await insertInMiddle(tester, controller);
    });

    testWidgets('CkMultilineTextField with maxLength preserves cursor in middle', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Hello world');

      await tester.pumpWidget(
        buildTestApp(
          CkMultilineTextField(
            controller: controller,
            validationType: CkValidationType.notRequired,
            maxLength: 50,
            enableCapitalization: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await insertInMiddle(tester, controller);
    });

    testWidgets('CkMultilineTextField with maxWords preserves cursor in middle', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Hello world');

      await tester.pumpWidget(
        buildTestApp(
          CkMultilineTextField(
            controller: controller,
            validationType: CkValidationType.notRequired,
            maxWords: 20,
            enableCapitalization: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await insertInMiddle(tester, controller);
    });
  });
}
