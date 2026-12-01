import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The people the scenes show. Fictional.
const people = [
  (name: 'Maya Lindqvist', initials: 'ML', role: 'Design lead'),
  (name: 'Jonah Reyes', initials: 'JR', role: 'iOS engineer'),
  (name: 'Aiko Tanaka', initials: 'AT', role: 'Product manager'),
  (name: 'Sam Okafor', initials: 'SO', role: 'Backend engineer'),
  (name: 'Lena Fischer', initials: 'LF', role: 'Researcher'),
  (name: 'Omar Haddad', initials: 'OH', role: 'Data scientist'),
];

/// Soft avatar colours, one per person.
const _avatarColors = [
  (Color(0xFFF7D9C4), Color(0xFF8A4B22)),
  (Color(0xFFCDE7F0), Color(0xFF1F5B70)),
  (Color(0xFFE3D7F5), Color(0xFF5A3C8C)),
  (Color(0xFFD5EDD8), Color(0xFF2E6B3A)),
  (Color(0xFFF6D6DE), Color(0xFF8C2F4A)),
  (Color(0xFFF3E8C4), Color(0xFF7A5E12)),
];

/// An avatar for person [index]: initials on a soft colour.
class PersonAvatar extends StatelessWidget {
  /// Creates the avatar of person [index].
  const PersonAvatar(this.index, {this.size, super.key});

  /// Which person.
  final int index;

  /// The avatar's diameter; the theme's when null.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _avatarColors[index % 6];
    final theme = UnaTheme.of(context);
    final side = size ?? theme.avatarTheme.size?.width ?? 40;
    return UnaAvatar(
      '',
      size: Size.square(side),
      backgroundColor: background,
      fallback: Text(
        people[index % 6].initials,
        style: theme.textTheme.small.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
          fontSize: side * .36,
        ),
      ),
    );
  }
}
