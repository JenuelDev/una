import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/carousel/carousel_autoplay.dart';
import 'package:example/docs/examples/carousel/carousel_cards.dart';
import 'package:example/docs/examples/carousel/carousel_photos.dart';

final carouselDoc = ComponentDoc(
  slug: 'carousel',
  title: 'Carousel',
  description:
      'Pages to swipe through, one or a few at a time, such as a post\'s '
      'photographs, a row of cards or an onboarding flow.',
  examples: [
    ComponentExample(
      id: 'carousel_photos',
      title: 'Photographs',
      description:
          'One page at a time, looping, with `showIndicator` laying the '
          'dots over the photograph. Drag with a finger or a trackpad; '
          'where a mouse is connected the previous and next buttons fade in '
          'under the pointer (`showArrows: true` shows them always). With '
          'the focus on the carousel, the arrow keys, Page Up, Page Down, '
          'Home and End turn the pages. Inside a scrolling column, give it '
          'a `height` or an `aspectRatio`.',
      minPreviewHeight: 300,
      builder: (_) => const CarouselPhotosExample(),
    ),
    ComponentExample(
      id: 'carousel_cards',
      title: 'Cards with the next one showing',
      description:
          '`viewportFraction` below 1 lets the neighbours show, the '
          'theme\'s gap apart unless `spacing` says otherwise. A '
          '`UnaCarouselController` moves the carousel from outside and '
          'notifies on each change of page, so the `UnaPageIndicator` under it '
          'follows along and takes taps.',
      minPreviewHeight: 240,
      builder: (_) => const CarouselCardsExample(),
    ),
    ComponentExample(
      id: 'carousel_autoplay',
      title: 'Moving on by itself',
      description:
          '`autoPlay` is how long each page stays. It waits while the '
          'pointer is over the carousel, while the focus is in it and '
          'while it is touched, and does not run under reduced motion or '
          'with a screen reader on. A pause button in the bottom corner '
          'stops it.',
      minPreviewHeight: 220,
      builder: (_) => const CarouselAutoplayExample(),
    ),
  ],
);
