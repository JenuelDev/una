import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../frames.dart';
import '../harness.dart';
import 'common.dart';

/// The size of the component wall.
const componentsSize = Size(1440, 900);

/// A wall of components in the default look: four columns of small scenes
/// over a soft wash, running off the top and the bottom.
class ComponentsScene extends StatelessWidget {
  /// Creates the wall in [brightness].
  const ComponentsScene({required this.brightness, super.key});

  /// Light or dark.
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final dark = brightness == Brightness.dark;
    return Aurora(
      base: dark ? const Color(0xFF0C111C) : const Color(0xFFEDF1F7),
      glows: dark
          ? const [
              (Color(0xFF27408F), Alignment.topLeft, .55),
              (Color(0xFF0E5C63), Alignment(.3, 1.3), .5),
              (Color(0xFF5B2A6E), Alignment(1.1, -.5), .45),
            ]
          : const [
              (Color(0xFFB3C3FA), Alignment.topLeft, .55),
              (Color(0xFFAEE9DA), Alignment(.3, 1.3), .5),
              (Color(0xFFF3CBEA), Alignment(1.1, -.5), .45),
              (Color(0xFFFFDDC4), Alignment(-.9, 1.2), .35),
            ],
      child: Panel(
        theme: imageTheme(brightness: brightness),
        background: false,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 36),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Column(64, [
                  _Visitors(),
                  _SignUp(),
                  _Display(),
                  _Budget(),
                ]),
              ),
              SizedBox(width: 20),
              Expanded(child: _Column(12, [_Stay(), _Chat(), _Filters()])),
              SizedBox(width: 20),
              Expanded(
                child: _Column(96, [
                  _Settings(),
                  _Palette(),
                  _Toasts(),
                  _Format(),
                  _Share(),
                  _Pages(),
                ]),
              ),
              SizedBox(width: 20),
              Expanded(
                child: _Column(30, [
                  _Storage(),
                  _Verify(),
                  _Goal(),
                  _Invite(),
                  _Loading(),
                  _Stats(),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A column of the wall, starting [lead] points above the top edge and cut
/// off at the bottom.
class _Column extends StatelessWidget {
  const _Column(this.lead, this.children);

  final double lead;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return OverflowBox(
      alignment: Alignment.topCenter,
      minHeight: 0,
      maxHeight: double.infinity,
      child: Transform.translate(
        offset: Offset(0, -lead),
        child: UnaColumn(
          gap: GapSize.lg,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: theme.textTheme.small.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _Visitors extends StatelessWidget {
  const _Visitors();

  static const _series = [
    ChartSeries(label: 'Desktop', values: [186, 305, 237, 173, 209, 314]),
    ChartSeries(label: 'Mobile', values: [80, 200, 120, 190, 130, 240]),
  ];

  @override
  Widget build(BuildContext context) {
    return const Card(
      title: Text('Visitors'),
      description: Text('January to June'),
      child: UnaColumn(
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 150,
            child: LineChart(
              labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
              series: _series,
              area: true,
              semanticLabel: 'Visitors by month',
            ),
          ),
          ChartLegend(entries: _series),
        ],
      ),
    );
  }
}

class _SignUp extends StatelessWidget {
  const _SignUp();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Create an account'),
      description: const Text('Enter your email to get started.'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Label('Email'),
          const TextField(
            initialValue: 'maya@orbit.example',
            leading: PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
          ),
          const Gap.md(),
          const _Label('Password'),
          const TextField(
            initialValue: 'correct horse',
            obscureText: true,
            leading: PhosphorIcon(PhosphorIconsRegular.lockSimple),
            trailing: PhosphorIcon(PhosphorIconsRegular.eye),
          ),
          const Gap.md(),
          Checkbox(
            value: true,
            onChanged: (_) {},
            label: const Text('Send me product updates'),
          ),
          const Gap.lg(),
          Button(onPressed: () {}, child: const Text('Create account')),
          const Gap.sm(),
          Button.outline(
            onPressed: () {},
            leading: const PhosphorIcon(PhosphorIconsRegular.key),
            child: const Text('Continue with a passkey'),
          ),
          const Gap.md(),
          Center(
            child: Text(
              'Already have an account? Sign in',
              style: theme.textTheme.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class _Display extends StatelessWidget {
  const _Display();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Appearance'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedControl<String>(
            value: 'dark',
            onChanged: (_) {},
            segments: const [
              Segment(
                value: 'light',
                icon: PhosphorIcon(PhosphorIconsRegular.sun),
                label: Text('Light'),
              ),
              Segment(
                value: 'dark',
                icon: PhosphorIcon(PhosphorIconsRegular.moon),
                label: Text('Dark'),
              ),
              Segment(
                value: 'system',
                icon: PhosphorIcon(PhosphorIconsRegular.desktop),
                label: Text('Auto'),
              ),
            ],
          ),
          const Gap.lg(),
          Row(
            children: [
              Text('Text size', style: theme.textTheme.small),
              const Spacer(),
              Text('110%', style: theme.textTheme.muted),
            ],
          ),
          const Gap.sm(),
          const Slider(initialValue: 62, max: 100),
        ],
      ),
    );
  }
}

class _Stay extends StatelessWidget {
  const _Stay();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Book a stay'),
      description: const Text('Three nights in June'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Calendar.range(
              initialMonth: DateTime(2027, 6),
              range: DateTimeRange(
                start: DateTime(2027, 6, 10),
                end: DateTime(2027, 6, 13),
              ),
              onRangeChanged: (_) {},
            ),
          ),
          const Gap.md(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r'$540', style: theme.textTheme.large),
                    Text('3 nights, 2 guests', style: theme.textTheme.caption),
                  ],
                ),
              ),
              Button(onPressed: () {}, child: const Text('Reserve')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chat extends StatelessWidget {
  const _Chat();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PersonAvatar(1, size: 36),
              const Gap.sm(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      people[1].name,
                      style: theme.textTheme.small.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text('Active now', style: theme.textTheme.caption),
                  ],
                ),
              ),
              IconButton.ghost(
                icon: const PhosphorIcon(PhosphorIconsRegular.phone),
                onPressed: () {},
              ),
            ],
          ),
          const Gap.md(),
          const ChatBubble(
            child: Text('Did the new palette land in the build?'),
          ),
          const Gap.sm(),
          const ChatBubble(
            direction: ChatBubbleDirection.outgoing,
            child: Text('It did, and dark mode came along by itself.'),
          ),
          const Gap.sm(),
          const ChatBubble(child: Text('Looks great on the phone.')),
          const Gap.md(),
          TextField(
            placeholder: const Text('Message'),
            trailing: PhosphorIcon(
              PhosphorIconsFill.paperPlaneRight,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Your review'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Rating(value: 4, onChanged: (_) {}),
              const Gap.sm(),
              Text('Very good', style: theme.textTheme.muted),
            ],
          ),
          const Gap.lg(),
          ChipGroup<String>.multiple(
            values: const {'Quiet', 'Great view'},
            onValuesChanged: (_) {},
            showCheckmark: true,
            items: const [
              ChipGroupItem(value: 'Quiet', label: Text('Quiet')),
              ChipGroupItem(value: 'Great view', label: Text('Great view')),
              ChipGroupItem(value: 'Clean', label: Text('Clean')),
              ChipGroupItem(value: 'Friendly', label: Text('Friendly')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final overline = Theme.of(context).style.overline;
    return ListSection(
      header: Text(overline.applyCase('Notifications')),
      children: [
        SwitchListTile(
          secondary: const PhosphorIcon(PhosphorIconsRegular.bell),
          title: const Text('Push notifications'),
          value: true,
          onChanged: (_) {},
        ),
        SwitchListTile(
          secondary: const PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
          title: const Text('Weekly digest'),
          subtitle: const Text('Every Monday morning'),
          value: false,
          onChanged: (_) {},
        ),
        ListTile(
          leading: const PhosphorIcon(PhosphorIconsRegular.speakerHigh),
          title: const Text('Sound'),
          value: const Text('Chime'),
          showChevron: true,
          onTap: () {},
        ),
        ListTile(
          leading: const PhosphorIcon(PhosphorIconsRegular.moonStars),
          title: const Text('Quiet hours'),
          value: const Text('22:00'),
          showChevron: true,
          onTap: () {},
        ),
      ],
    );
  }
}

class _Palette extends StatelessWidget {
  const _Palette();

  @override
  Widget build(BuildContext context) {
    return Command(
      autofocus: false,
      decoration: const UnaDecoration(shadows: Shadows.md),
      placeholder: const Text('Type a command or search…'),
      groups: [
        CommandGroup(
          heading: 'Suggestions',
          items: [
            CommandItem(
              label: 'New board',
              value: 'board',
              leading: const PhosphorIcon(PhosphorIconsRegular.kanban),
              trailing: const Kbd.group(['Ctrl', 'N']),
              onSelected: () {},
            ),
            CommandItem(
              label: 'Invite people',
              value: 'invite',
              leading: const PhosphorIcon(PhosphorIconsRegular.userPlus),
              onSelected: () {},
            ),
            CommandItem(
              label: 'Switch theme',
              value: 'theme',
              leading: const PhosphorIcon(PhosphorIconsRegular.palette),
              trailing: const Kbd.group(['Ctrl', 'T']),
              onSelected: () {},
            ),
          ],
        ),
      ],
    );
  }
}

class _Toasts extends StatelessWidget {
  const _Toasts();

  @override
  Widget build(BuildContext context) {
    return UnaColumn(
      gap: GapSize.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Toast(
          variant: ToastVariant.success,
          title: Text('Changes saved'),
          description: Text('Your profile is up to date.'),
        ),
        Toast(
          title: const Text('Message archived'),
          action: Button.outline(
            size: ButtonSize.sm,
            onPressed: () {},
            child: const Text('Undo'),
          ),
        ),
      ],
    );
  }
}

class _Format extends StatelessWidget {
  const _Format();

  @override
  Widget build(BuildContext context) {
    return Card(
      style: const CardTheme(padding: EdgeInsets.all(12)),
      child: Row(
        children: [
          ToggleGroup<String>.multiple(
            values: const {'bold', 'italic'},
            variant: ToggleVariant.outline,
            onValuesChanged: (_) {},
            items: const [
              ToggleGroupItem(
                value: 'bold',
                child: PhosphorIcon(PhosphorIconsRegular.textB),
              ),
              ToggleGroupItem(
                value: 'italic',
                child: PhosphorIcon(PhosphorIconsRegular.textItalic),
              ),
              ToggleGroupItem(
                value: 'underline',
                child: PhosphorIcon(PhosphorIconsRegular.textUnderline),
              ),
            ],
          ),
          const Spacer(),
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.link),
            onPressed: () {},
          ),
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.image),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _Storage extends StatelessWidget {
  const _Storage();

  static const _segments = [
    ChartSegment(label: 'Photos', value: 28),
    ChartSegment(label: 'Apps', value: 19),
    ChartSegment(label: 'Messages', value: 11),
    ChartSegment(label: 'System', value: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Storage'),
      description: const Text('64 of 128 GB used'),
      child: UnaColumn(
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 170,
            child: DonutChart(
              segments: _segments,
              semanticLabel: 'Storage by kind',
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('64', style: theme.textTheme.h3),
                  Text('GB', style: theme.textTheme.caption),
                ],
              ),
            ),
          ),
          const ChartLegend(entries: _segments),
        ],
      ),
    );
  }
}

class _Verify extends StatelessWidget {
  const _Verify();

  @override
  Widget build(BuildContext context) {
    return Card(
      title: const Text('Check your inbox'),
      description: const Text('We sent a code to maya@orbit.example.'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: OtpField(
              maxLength: 6,
              initialValue: '4281',
              children: [
                OtpFieldGroup(
                  children: [OtpFieldSlot(), OtpFieldSlot(), OtpFieldSlot()],
                ),
                PhosphorIcon(PhosphorIconsRegular.dotOutline),
                OtpFieldGroup(
                  children: [OtpFieldSlot(), OtpFieldSlot(), OtpFieldSlot()],
                ),
              ],
            ),
          ),
          const Gap.lg(),
          Button(onPressed: () {}, child: const Text('Verify')),
        ],
      ),
    );
  }
}

class _Goal extends StatelessWidget {
  const _Goal();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Row(
        children: [
          ProgressRing(
            value: .72,
            size: 88,
            strokeWidth: 8,
            sweepAngle: math.pi * 1.5,
            child: Text(
              '72%',
              style: theme.textTheme.large.copyWith(
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
          const Gap.lg(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly goal', style: theme.textTheme.small),
                const SizedBox(height: 2),
                Text('18 of 25 tasks', style: theme.textTheme.muted),
                const Gap.sm(),
                Badge.secondary(
                  backgroundColor: theme.colorScheme.successMuted,
                  foregroundColor: theme.colorScheme.success,
                  child: const Text('On track'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Invite extends StatelessWidget {
  const _Invite();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Row(
        children: [
          AvatarGroup(
            size: 32,
            overlap: 6,
            children: [for (var i = 0; i < 5; i++) PersonAvatar(i, size: 32)],
          ),
          const Gap.sm(),
          Expanded(child: Text('+3 more', style: theme.textTheme.muted)),
          Button.outline(
            size: ButtonSize.sm,
            onPressed: () {},
            leading: const PhosphorIcon(PhosphorIconsRegular.userPlus),
            child: const Text('Invite'),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Row(
        children: [
          Skeleton.circle(size: 40, animate: false),
          Gap.md(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 160, height: 12),
                SizedBox(height: 10),
                Skeleton(width: 110, height: 12),
              ],
            ),
          ),
          Spinner(size: 18),
        ],
      ),
    );
  }
}

class _Budget extends StatelessWidget {
  const _Budget();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Budgets'),
      description: const Text('November'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in const [
            ('Groceries', .63),
            ('Eating out', .92),
            ('Transport', .21),
          ]) ...[
            Row(
              children: [
                Text(label, style: theme.textTheme.small),
                const Spacer(),
                Text(
                  '${(value * 100).round()}%',
                  style: theme.textTheme.muted,
                ),
              ],
            ),
            const Gap.xs(),
            ProgressBar(value: value),
            const Gap.md(),
          ],
        ],
      ),
    );
  }
}

class _Share extends StatelessWidget {
  const _Share();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      title: const Text('Share document'),
      description: const Text('Anyone with the link can view.'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: TextField(
                  initialValue: 'orbit.example/d/8f2k',
                  readOnly: true,
                ),
              ),
              const Gap.sm(),
              IconButton.outline(
                icon: const PhosphorIcon(PhosphorIconsRegular.copy),
                onPressed: () {},
              ),
            ],
          ),
          const Gap.lg(),
          for (final (i, access) in const [(0, 'Owner'), (3, 'Can edit')])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  PersonAvatar(i, size: 32),
                  const Gap.sm(),
                  Expanded(
                    child: Text(people[i].name, style: theme.textTheme.small),
                  ),
                  Text(access, style: theme.textTheme.muted),
                ],
              ),
            ),
          const Gap.md(),
          Row(
            children: [
              Expanded(
                child: Button.secondary(
                  onPressed: () {},
                  child: const Text('Cancel'),
                ),
              ),
              const Gap.sm(),
              Expanded(
                child: Button(
                  onPressed: () {},
                  leading: const PhosphorIcon(PhosphorIconsRegular.shareFat),
                  child: const Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pages extends StatelessWidget {
  const _Pages();

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Pagination(page: 2, pageCount: 3, onPageChanged: (_) {}),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget stat(String value, String label, List<double> values) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.h4),
                Text(label, style: theme.textTheme.muted),
              ],
            ),
          ),
          Sparkline(values: values),
        ],
      ),
    );
    return Card(
      child: Column(
        children: [
          stat('24,816', 'Users', const [12, 18, 15, 22, 19, 28, 31]),
          stat(r'$48.2k', 'Revenue', const [8, 9, 14, 12, 19, 21, 27]),
          stat('3.62%', 'Conversion', const [3, 4, 3, 5, 4, 6, 6]),
        ],
      ),
    );
  }
}
