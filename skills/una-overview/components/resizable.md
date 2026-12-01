# Resizable

Resizable panel groups and layouts, with nesting and drag handles.

## Default

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ResizableBasicExample extends StatelessWidget {
  const ResizableBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return SizedBox(
      width: 300,
      height: 200,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: theme.radius,
          border: Border.all(color: theme.colorScheme.border),
        ),
        child: ClipRRect(
          borderRadius: theme.radius,
          child: UnaResizablePanelGroup(
            showHandle: true,
            children: [
              UnaResizablePanel(
                id: 0,
                defaultSize: .5,
                minSize: .2,
                child: const Center(child: Text('One')),
              ),
              UnaResizablePanel(
                id: 1,
                defaultSize: .5,
                child: UnaResizablePanelGroup(
                  axis: Axis.vertical,
                  showHandle: true,
                  children: [
                    UnaResizablePanel(
                      id: 0,
                      defaultSize: .5,
                      child: const Center(child: Text('Two')),
                    ),
                    UnaResizablePanel(
                      id: 1,
                      defaultSize: .5,
                      child: const Center(child: Text('Three')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```
