import 'package:flutter/material.dart';

const catalogRailWidth = 196.0;
bool usesCatalogRail(Size viewport) =>
    viewport.width >= 1000 && viewport.height >= 480;

/// Keep the reading order on phones and use the available width on laptops.
class TabColumns extends StatelessWidget {
  const TabColumns({
    super.key,
    required this.leading,
    required this.details,
    this.trailing = const [],
  });
  final List<Widget> leading, details, trailing;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final split = box.maxWidth >= 750 && details.isNotEmpty;
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: split ? 1120 : 620),
          child: split
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 9, child: column([...leading, ...trailing])),
                    const SizedBox(width: 24),
                    Expanded(flex: 11, child: column(details)),
                  ],
                )
              : column([...leading, ...details, ...trailing]),
        ),
      );
    },
  );
}
