import 'package:example/common/theme_editor/color_tokens.dart';
import 'package:example/common/theme_editor/editor_config.dart';
import 'package:example/common/theme_editor/style_field.dart';
import 'package:example/common/theme_editor/style_fields.g.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

import 'support.dart';

/// The exported style is the style the editor shows, on a desktop and on a
/// phone.
///
/// The export is text, written from [StyleExport]: the `copyWith`
/// arguments on the style and, where needed, on its phone metrics. These
/// tests evaluate that structure the way the printed code would be
/// evaluated — the style's `copyWith`, and an explicit `mobile:` used as
/// given — and compare every `StyleTokens` field with the tokens the
/// editor's theme is built from, for both form factors. They also check
/// that the text is that structure, that each value's source is the value,
/// and that nothing is printed that changes nothing.
void main() {
  setUpAll(setUpFonts);

  /// The field table by name.
  final fields = {for (final field in styleFields) field.name: field};

  bool same(Object? a, Object? b) =>
      a is List && b is List ? listEquals(a, b) : a == b;

  StyleTokens applied(StyleTokens tokens, Map<String, Object> arguments) {
    var result = tokens;
    for (final MapEntry(:key, :value) in arguments.entries) {
      result = fields[key]!.write(result, value);
    }
    return result;
  }

  /// What the exported style code builds.
  StyleTokens evaluate(StyleExport export) {
    final base = export.style.tokens;
    final desktop = applied(base, export.desktop);
    final mobile = export.mobile;
    if (mobile == null) return desktop;
    return desktop.copyWith(
      mobile: applied(base.forFormFactor(FormFactor.mobile), mobile),
    );
  }

  /// A value for [field] other than [current], for a config built through
  /// the editor's own `withStyleValue`.
  Object otherValue(StyleField field, Object? current) => switch (field.kind) {
    StyleFieldKind.number =>
      field.name.endsWith('Scale')
          ? ((current as double?) ?? 1) + .25
          : ((current as double?) ?? 10) + 3,
    StyleFieldKind.fraction => current == .37 ? .63 : .37,
    StyleFieldKind.toggle => !((current as bool?) ?? false),
    StyleFieldKind.radius => RadiusToken.values.firstWhere(
      (v) => v != current,
    ),
    StyleFieldKind.fill => UnaSurfaceFill.values.firstWhere(
      (v) => v != current,
    ),
    StyleFieldKind.shadow => StyleField.shadows.values.firstWhere(
      (v) => !same(v, current),
    ),
    StyleFieldKind.textRole => TextRole(
      fontSize: ((current as TextRole?)?.fontSize ?? 14) + 2,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: .2,
    ),
    StyleFieldKind.motion => StyleField.motions.values.firstWhere(
      (v) => v != current,
    ),
  };

  ThemeEditorConfig edit(
    ThemeEditorConfig config,
    StyleField field,
    FormFactor formFactor,
  ) => config.withStyleValue(
    field,
    formFactor,
    otherValue(field, field.read(config.tokensFor(formFactor))),
  );

  /// One field of every kind edited on [formFactor], the [skip]th of each.
  ThemeEditorConfig everyKind(
    ThemeEditorConfig config,
    FormFactor formFactor, {
    int skip = 0,
  }) {
    var result = config;
    for (final kind in StyleFieldKind.values) {
      final ofKind = styleFields.where((f) => f.kind == kind).toList();
      result = edit(result, ofKind[skip % ofKind.length], formFactor);
    }
    return result;
  }

  ThemeEditorConfig everyField(ThemeEditorConfig config, FormFactor ff) {
    var result = config;
    for (final field in styleFields) {
      result = edit(result, field, ff);
    }
    return result;
  }

  final configurations = <String, ThemeEditorConfig>{
    'the default': const ThemeEditorConfig(),
    'a shared edit and a page margin': const ThemeEditorConfig(
      styleEdits: StyleEdits({'buttonRadius': RadiusToken.full}),
      pageMarginScale: 1.5,
    ),
    'a shared edit alone': const ThemeEditorConfig(
      styleEdits: StyleEdits({'buttonRadius': RadiusToken.full}),
    ),
    'a phone-only edit': const ThemeEditorConfig().withStyleValue(
      fields['buttonHeight']!,
      FormFactor.mobile,
      50.0,
    ),
    'a desktop edit the phone overrides': const ThemeEditorConfig()
        .withStyleValue(
          fields['buttonRadius']!,
          FormFactor.desktop,
          RadiusToken.full,
        )
        .withStyleValue(
          fields['buttonRadius']!,
          FormFactor.mobile,
          RadiusToken.sm,
        ),
    'one edit of every kind on sharp, with the quick controls': everyKind(
      everyKind(
        const ThemeEditorConfig(
          style: StylePreset.sharp,
          cardOpacity: .6,
          barOpacity: .7,
          glassBlur: 12,
          pageMarginScale: 1.5,
          cardPaddingScale: .8,
          bottomBarFloating: true,
        ),
        FormFactor.desktop,
      ),
      FormFactor.mobile,
      skip: 1,
    ),
    'colour edits and a seed': const ThemeEditorConfig(
      seed: Color(0xFF0E7C66),
      neutral: Color(0xFF6B5B95),
      styleEdits: StyleEdits({'cardRadius': RadiusToken.sm}),
    ).withColor(colorTokens.first, Brightness.light, const Color(0xFF123456)),
    for (final style in StylePreset.values) ...{
      'every field on the desktop, ${style.name}': everyField(
        ThemeEditorConfig(style: style),
        FormFactor.desktop,
      ),
      'every field on the phone, ${style.name}': everyField(
        ThemeEditorConfig(style: style),
        FormFactor.mobile,
      ),
      'every field on both, ${style.name}': everyField(
        everyField(
          ThemeEditorConfig(style: style, pageMarginScale: 2),
          FormFactor.desktop,
        ),
        FormFactor.mobile,
      ),
    },
  };

  for (final MapEntry(key: name, value: config) in configurations.entries) {
    group(name, () {
      final export = config.styleExport;

      test('builds the tokens the editor shows, on either form factor', () {
        final exported = evaluate(export);
        for (final formFactor in FormFactor.values) {
          final shown = config.tokensFor(formFactor);
          final built = exported.forFormFactor(formFactor);
          final differing = [
            for (final field in styleFields)
              if (!same(field.read(built), field.read(shown)))
                '${field.name}: exported ${field.read(built)}, '
                    'shown ${field.read(shown)}',
          ];
          expect(differing, isEmpty, reason: '$formFactor');
          // And the theme built from it, as the app would build it.
          expect(
            UnaThemeData(style: exported).withFormFactor(formFactor).style,
            config.build().withFormFactor(formFactor).style,
            reason: '$formFactor',
          );
        }
        expect(exported, config.styleTokens);
      });

      test('prints only what changes something', () {
        final base = config.style.tokens;
        final mobileBase = base.forFormFactor(FormFactor.mobile);
        for (final MapEntry(:key, :value) in export.desktop.entries) {
          expect(same(fields[key]!.read(base), value), isFalse, reason: key);
        }
        for (final MapEntry(:key, :value) in (export.mobile ?? {}).entries) {
          expect(
            same(fields[key]!.read(mobileBase), value),
            isFalse,
            reason: 'mobile $key',
          );
        }
        // `mobile:` only where the desktop arguments alone would leave the
        // phone wrong.
        final withoutMobile = applied(base, export.desktop);
        expect(
          export.mobile != null,
          withoutMobile.forFormFactor(FormFactor.mobile) !=
              config.tokensFor(FormFactor.mobile),
        );
      });

      test('is the text the export prints, with each value as source', () {
        final snippet = config.toDartSnippet();
        final code = export.code;
        if (code.length == 1 && config.styleTokens == StyleTokens.fluid) {
          expect(snippet, isNot(contains('style:')));
        } else {
          expect(snippet, contains('style: ${code.join('\n  ')}'));
        }
        for (final arguments in [export.desktop, ?export.mobile]) {
          for (final MapEntry(:key, :value) in arguments.entries) {
            final field = fields[key]!;
            final source = field.toSource(value);
            expect(code, contains(endsWith('$key: $source,')), reason: key);
            // The source names the value, not a stand-in for it.
            switch (value) {
              case final double v:
                expect(double.parse(source), v, reason: key);
              case final List<BoxShadow> v:
                expect(StyleField.shadowName(v), isNotNull, reason: key);
              case final Motion v:
                expect(StyleField.motionName(v), isNotNull, reason: key);
              case final TextRole v:
                for (final n in [v.fontSize, ?v.height, ?v.letterSpacing]) {
                  expect(double.parse(_number(n)), n, reason: key);
                }
            }
          }
        }
      });
    });
  }

  test('a desktop edit the phone shares reaches the exported phone tokens', () {
    // The review's case: a scaled margin makes the phone tokens explicit,
    // and an explicit `mobile:` is used as given.
    final config = configurations['a shared edit and a page margin']!;
    expect(config.styleExport.mobile, {
      'pagePaddingX': 24.0,
      'pagePaddingY': 24.0,
      'buttonRadius': RadiusToken.full,
    });
    expect(
      config.toDartSnippet(),
      contains('''
  style: StyleTokens.fluid.copyWith(
    pagePaddingX: 36,
    pagePaddingY: 36,
    buttonRadius: RadiusToken.full,
    mobile: StyleTokens.fluid.forFormFactor(FormFactor.mobile).copyWith(
      pagePaddingX: 24,
      pagePaddingY: 24,
      buttonRadius: RadiusToken.full,
    ),
  ),'''),
    );
  });
}

String _number(double value) {
  final rounded = double.parse(value.toStringAsFixed(3));
  return rounded == rounded.roundToDouble()
      ? rounded.toInt().toString()
      : rounded.toString();
}
