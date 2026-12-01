import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A large title. Scroll: it slides under the toolbar, the same title fades
/// in small, and the bar takes its surface. Pull down at the top and the
/// title grows a little.
class SliverAppBarLargeExample extends StatelessWidget {
  const SliverAppBarLargeExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      child: UnaScaffold(
        // No `appBar`: the bar is the first sliver of the page.
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            UnaSliverAppBar.large(
              title: const Text('Library'),
              subtitle: const Text('128 albums'),
              actions: [
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.plus),
                  semanticLabel: 'Add',
                  onPressed: () {},
                ),
              ],
            ),
            SliverList.builder(
              itemCount: 30,
              itemBuilder: (context, index) => UnaListTile(
                leading: const UnaIconTile(
                  icon: PhosphorIcon(PhosphorIconsRegular.vinylRecord),
                ),
                title: Text('Album ${index + 1}'),
                subtitle: const Text('12 songs'),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
