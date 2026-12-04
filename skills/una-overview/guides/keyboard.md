# The software keyboard: room for it, and the field in view

On a phone the keyboard covers the bottom third of the screen or more.
Two things have to happen, and they are separate:

1. **Room.** The screen ends where the keyboard begins.
2. **Reveal.** The field being typed in is scrolled into what is left.

una does both when a screen is built from its own parts. What is left to
the app is one thing: **a screen with a text field must scroll.** A fixed
`Column` has nowhere to go when its height shrinks. It overflows, or the
field stays behind the keys.

## The rules

- A screen with a text field is a `UnaScaffold` (or a
  `UnaNavigationScaffold`) whose body scrolls:
  `UnaPageContainer(scrollable: true)`, a `ListView` or a
  `CustomScrollView`.
- What stays at the bottom of the screen (a composer, Save and Cancel) goes
  in the scaffold's `footer`, not at the end of a `Column` in the body. A
  footer is laid over the page with no background: a button floats there,
  a composer brings its own ground.
- A field's label, description and error belong to the field:
  `UnaTextFormField(label:, description:)` or an `InputDecorator`, not
  separate `Text` widgets beside a bare `UnaTextField`.
- Never read `MediaQuery.viewInsets`, pad by the keyboard's height, call
  `Scrollable.ensureVisible` from a focus listener, or wait 300 ms for the
  keyboard. Each of those is already done, and doing it again does it
  twice.
- Never turn off `resizeToAvoidBottomInset` to silence an overflow. Make
  the page scroll.

## What each part does

| Part | With the keyboard up |
| --- | --- |
| `UnaScaffold`, `UnaNavigationScaffold` | The body ends at the keyboard and is told of none (`viewInsets.bottom` is 0 inside). `footer`, `bottomSheet` and the FAB ride above it; `bottomNavigationBar` stays and is covered. |
| `UnaSidebarScaffold` | Its body ends at the keyboard too (`resizeToAvoidBottomInset`, on by default). |
| `UnaTextField`, `UnaTextarea` and every field built on them (`UnaTextFormField`, `UnaSearchField`, `UnaOtpField`, `UnaTagField`, `UnaDateField`, `UnaTimeField`, `UnaAutocomplete`) | When it takes the focus, is typed in, or the keyboard comes up, the scroll view around it brings the **whole field** into view: the label, description and error of its form field included, clear of the app bar and of a `footer`. A field taller than the view (a long text area) keeps its caret in view instead. |
| `showUnaSheet` | The sheet stands on the keyboard and its detents are measured in what is left. Its content scrolls unless `scrollable: false`. |
| `showUnaDialog` | The dialog is centred in what is left; its content scrolls. |
| `UnaPopover`, menus, a `UnaSelect`'s list, `UnaAutocomplete`'s suggestions, `showUnaPopover` | Kept above the keyboard: opened above the anchor when there is no room under it, and never taller than what is left. |
| `UnaChatList` | Insets itself by the bars and the `footer` over it, so the newest message rests on a composer that rides the keyboard. |
| `UnaToaster` | Toasts ride above the keyboard. |
| Every scroll view (on Android and iOS, natively and in a browser) | A finger dragging it lets the keyboard go. |
| `KeyboardAvoider` | Makes the room for a screen that has none of the above around it. |

## A form screen

```dart
UnaScaffold(
  appBar: const UnaAppBar(title: Text('Edit profile')),
  // Rises with the keyboard; the page scrolls under it.
  footer: SafeArea(
    top: false,
    child: UnaPadding.all(
      4,
      child: UnaButton(onPressed: _save, child: const Text('Save')),
    ),
  ),
  body: UnaPageContainer(
    scrollable: true,
    child: UnaForm(
      key: _formKey,
      child: UnaColumn(
        gap: GapSize.lg,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // TextInputAction and TextInputType: package:flutter/services.dart
          UnaTextFormField(
            id: 'name',
            label: const Text('Name'),
            textInputAction: TextInputAction.next,
          ),
          UnaTextFormField(
            id: 'email',
            label: const Text('Email'),
            description: const Text('We only use it to sign you in.'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
    ),
  ),
)
```

Nothing in it mentions the keyboard. The scaffold makes the room, the page
container scrolls, and each field brings itself and its label into view,
clear of the Save bar.

A short form with its button at the bottom of the page when there is
room, and under the fields when there is not:

```dart
body: CustomScrollView(
  slivers: [
    SliverFillRemaining(
      hasScrollBody: false,
      child: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...fields,
            const Spacer(),
            UnaButton(onPressed: _continue, child: const Text('Continue')),
          ],
        ),
      ),
    ),
  ],
)
```

## A composer at the bottom

```dart
UnaScaffold(
  appBar: const UnaAppBar(title: Text('Ada')),
  // A UnaTextField and a send button, in a SafeArea, on a ground of its
  // own: a footer is laid over the page and has no background.
  footer: ColoredBox(
    color: UnaTheme.of(context).colorScheme.background,
    child: const Composer(),
  ),
  // No padding: the list rests its newest message on the footer.
  body: UnaChatList<Message>(messages: messages, idOf: (m) => m.id, ...),
)
```

The footer rides the keyboard, and the list insets itself by the bars and
the footer as a `ListView` does (unless it is given a `padding`, which is
then used as it is), so its newest message stays in view above the
composer. Dragging the list lets the keyboard go. On a
native phone a tap on Send leaves the focus in the field. A mobile browser
unfocuses a field on any tap outside it, Send included: give the
composer's field `onTapOutside: (_) {}` so that it keeps the keyboard
until the list is dragged.

## In a sheet or a dialog

```dart
showUnaSheet<void>(
  context: context,
  builder: (context) => UnaSheet(
    title: const Text('New task'),
    actions: [UnaButton(onPressed: _add, child: const Text('Add'))],
    child: const UnaTextField(autofocus: true, placeholder: Text('Title')),
  ),
);
```

No padding for the keyboard, no `isScrollControlled`, no
`SingleChildScrollView` of your own. A sheet built with `builder:` in
place of `child:` scrolls with the list you return, which has to be a
scroll view for a field in it to be revealed.

## A screen with no scaffold

`KeyboardAvoider` pads its child by the keyboard and tells it of none, so
nothing inside makes room a second time:

```dart
KeyboardAvoider(
  child: UnaPageContainer(scrollable: true, child: form),
)
```

Use it for a page or an overlay of your own that reaches the bottom of the
screen with no `UnaScaffold`, sheet or dialog around it. Inside one of
those it changes nothing. It makes the room only: the child still has to
scroll.

## Next, done and letting the keyboard go

- `textInputAction: TextInputAction.next` on every field but the last
  moves the focus on, and the next field brings itself into view.
  `TextInputAction.done` with `onSubmitted` on the last one submits.
- A drag on any scroll view lets the keyboard go on a phone. One list
  keeps it with `keyboardDismissBehavior:
  ScrollViewKeyboardDismissBehavior.manual`; a whole app with
  `UnaApp(scrollBehavior: const UnaScrollBehavior(keyboardDismissBehavior:
  ScrollViewKeyboardDismissBehavior.manual))`. Scrolling the text inside a
  text area, or the suggestions in a popover, never does.
- A number pad has no return key. Give such a field
  `keyboardToolbarBuilder: (context) => const UnaDefaultKeyboardToolbar()`
  (previous, next, done), or let the page's scroll dismiss it.
- A tap outside a field does not unfocus it on a native phone (in a
  mobile browser and on a desktop it does). Where a tap on the page should
  let the keyboard go, say so on the field:
  `onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus()`.

## Mistakes

| Wrong | Right |
| --- | --- |
| `body: UnaPageContainer(child: UnaColumn(children: [fields, button]))` on a screen with text fields | `UnaPageContainer(scrollable: true, ...)`, or a `ListView` |
| `Column(children: [Expanded(child: list), Composer()])` as the body | `UnaScaffold(footer: Composer(), body: list)` |
| `Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom))` in a scaffold's body, a sheet or a dialog | nothing: the inset is 0 there because it is already spent |
| `resizeToAvoidBottomInset: false` because the page overflowed | keep it on and make the body scroll |
| `focusNode.addListener(() => Scrollable.ensureVisible(...))`, `Future.delayed(const Duration(milliseconds: 300))` | nothing: the field does it, also when the keyboard comes up after the focus |
| `Column(children: [Text('Email'), UnaTextField(), Text(error)])` | `UnaTextFormField(label:, description:)` with a validator: revealed together, and read as one by a screen reader |
| `SizedBox(height: MediaQuery.sizeOf(context).height, child: form)` | let the scroll view size its content |
| `SingleChildScrollView(physics: const NeverScrollableScrollPhysics(), ...)` around fields | a scroll view that scrolls: one that cannot be scrolled cannot reveal |
| A popover placed by hand under a field with `Positioned` | `UnaPopover`, `UnaAutocomplete` or `showUnaPopover`, which stay above the keys |
| A custom full-screen overlay with a field and no scaffold | `KeyboardAvoider` around a scrolling child |

## What a debug build tells you

When a `UnaTextField` has the focus and its caret is still behind the
keyboard once the keyboard has stopped moving, a debug build prints, once
per field:

```text
══╡ una: a focused text field is behind the keyboard ╞══
The text field "Email" has the focus and its caret is at y=640, under the
software keyboard, which starts at y=508.
No vertical scroll view contains the field, so nothing can bring it into
view. ...
```

It names the cause: nothing scrolls, or the scroll view reaches under the
keyboard (no scaffold, or `resizeToAvoidBottomInset: false`). Fix the
screen; `KeyboardAvoider.debugCheckCoveredFields = false` silences it.

## Test it

A widget test has no keyboard unless it is given one, so a screen that
hides its fields passes every test that does not ask. Paste this helper
into the app's tests and call it for every screen with a text field:

```dart
/// Types in every text field on the screen with the keyboard up, and
/// expects each one to end above it and the screen not to overflow.
///
/// With a sheet or a dialog open, pass it as [within]: the page under it is
/// still in the tree, fields and all.
Future<void> expectFieldsClearTheKeyboard(
  WidgetTester tester, {
  Finder? within,
  double keyboard = 336,
}) async {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  final keyboardTop = view.physicalSize.height / ratio - keyboard;
  addTearDown(view.resetViewInsets);

  final fields = within == null
      ? find.byType(EditableText)
      : find.descendant(of: within, matching: find.byType(EditableText));
  final count = fields.evaluate().length;
  expect(count, greaterThan(0), reason: 'no text field on this screen');
  for (var i = 0; i < count; i++) {
    final field = fields.at(i);
    await tester.ensureVisible(field);
    await tester.pump();
    await tester.showKeyboard(field);
    view.viewInsets = FakeViewPadding(bottom: keyboard * ratio);
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.takeException(),
      isNull,
      reason: 'the screen overflowed with field $i focused',
    );
    expect(
      tester.getRect(field).bottom,
      lessThanOrEqualTo(keyboardTop),
      reason: 'field $i is behind the keyboard',
    );
    view.resetViewInsets();
    await tester.pump();
  }
}
```

```dart
testWidgets('the profile form clears the keyboard', (tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844); // a phone
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const UnaApp(home: EditProfilePage()));
  await expectFieldsClearTheKeyboard(tester);
});
```

The helper checks the outcome, not the structure: a composer at the end of
a body `Column` and a label beside a bare field can both pass it. Read the
screen against the rules above as well. For a sheet or a dialog, open it
first and pass `within: find.byType(UnaSheet)` (or `UnaDialog`).

Set the insets on `tester.view`, as here, not in a `MediaQuery` of your
own: the fields listen to the window, and a faked `MediaQuery` never tells
them the keyboard came. On a device, check the last field of the longest
form, a field in a sheet, and a field at the bottom of a list.

## In a browser

A mobile browser reports its keyboard to Flutter while a field is being
edited, so everything above holds on the web with no code of its own:
never branch on `kIsWeb` for the keyboard. Safari adds a bar of its own
over the keys (previous, next, done), which is counted as keyboard. The
one difference is the tap outside a field, above.

Safari on an iPhone zooms a page in for a text input under 16 pixels, so
a phone's fields are 16 in every style. Keep a field you style yourself
at 16 or more on a phone: a smaller one does not zoom either (a
`UnaTextField` under 16 has Safari lay out its hidden input at 16), but
Safari's own selection then drifts from the text Flutter draws. No
`maximum-scale=1` in `web/index.html`: Flutter replaces the viewport tag
when it starts.

See also: [app-structure.md](app-structure.md), [forms.md](forms.md),
[overlays.md](overlays.md), [mistakes.md](mistakes.md),
[text-field.md](../components/text-field.md),
[keyboard-toolbar.md](../components/keyboard-toolbar.md).
