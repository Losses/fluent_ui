import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _box({bool? themeAnimates, bool? boxAnimates}) {
  return FluentApp(
    theme: FluentThemeData(cursorOpacityAnimates: themeAnimates),
    home: ScaffoldPage(
      content: Center(
        child: TextBox(autofocus: true, cursorOpacityAnimates: boxAnimates),
      ),
    ),
  );
}

EditableTextState _editable(WidgetTester tester) =>
    tester.state<EditableTextState>(find.byType(EditableText));

void main() {
  test('the theme fades the cursor unless told otherwise', () {
    expect(FluentThemeData().cursorOpacityAnimates, isTrue);
    expect(
      FluentThemeData()
          .copyWith(cursorOpacityAnimates: false)
          .cursorOpacityAnimates,
      isFalse,
    );
  });

  testWidgets('a fading cursor asks for a frame at every vsync',
      (tester) async {
    await tester.pumpWidget(_box());
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets(
      'with a blinking theme, a focused box blinks without asking for frames '
      'between', (tester) async {
    await tester.pumpWidget(_box(themeAnimates: false));
    await tester.pump();
    expect(_editable(tester).widget.focusNode.hasFocus, isTrue);
    final visible = _editable(tester).cursorCurrentlyVisible;

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pump(const Duration(milliseconds: 500));
    expect(_editable(tester).cursorCurrentlyVisible, isNot(visible));
  });

  testWidgets('a box chooses for itself over the theme', (tester) async {
    await tester.pumpWidget(_box(themeAnimates: false, boxAnimates: true));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
  });
}
