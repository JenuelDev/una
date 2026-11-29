import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/avatar/avatar_default.dart';

final avatarDoc = ComponentDoc(
  slug: 'avatar',
  title: 'Avatar',
  description:
      'A person\'s picture, from a URL or an asset path, with a fallback '
      'such as their initials.',
  examples: [
    ComponentExample(
      id: 'avatar_default',
      title: 'Default',
      description:
          '`fallback` shows while the image loads, when it fails, or when '
          'the source is empty. Without a `semanticLabel` the avatar is '
          'decorative, as it is beside the name it belongs to.',
      builder: (_) => const AvatarDefaultExample(),
    ),
  ],
);
