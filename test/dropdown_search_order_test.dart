import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_form_toolkit/smart_form_toolkit.dart';

void main() {
  for (final fails in [false, true]) {
    testWidgets('ignore stale search ${fails ? "errors" : "results"}', (
      tester,
    ) async {
      final first = Completer<List<String>>();
      const delay = Duration(milliseconds: 50);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartSearchableDropdown<String>(
              name: 'city',
              debounce: delay,
              search: (query) =>
                  query == 'a' ? first.future : Future.value(['Result for ab']),
              itemBuilder: (_, item, selected) => Text(item),
            ),
          ),
        ),
      );
      final input = find.byType(EditableText);
      await tester.enterText(input, 'a');
      await tester.pump(delay);
      await tester.enterText(input, 'ab');
      await tester.pump(delay);
      await tester.pump();
      expect(find.text('Result for ab'), findsOneWidget);
      if (fails) {
        first.completeError(StateError('Old request failed'));
      } else {
        first.complete(['Result for a']);
      }
      await tester.pump();
      await tester.pump();
      expect(find.text('Result for ab'), findsOneWidget);
      expect(find.text('Result for a'), findsNothing);
      await tester.tap(find.text('Result for ab'));
      await tester.pump();
      expect(
        tester.widget<EditableText>(input).controller.text,
        'Result for ab',
      );
    });
  }
}
