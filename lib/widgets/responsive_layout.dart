import 'package:flutter/material.dart';

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 720,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class ResponsiveTileGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ResponsiveTileGrid({
    super.key,
    required this.children,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        final rows = <Widget>[];

        for (int i = 0; i < children.length; i += columns) {
          final end = (i + columns < children.length)
              ? i + columns
              : children.length;
          final rowItems = children.sublist(i, end);

          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int j = 0; j < columns; j++) ...[
                    Expanded(
                      child: j < rowItems.length
                          ? rowItems[j]
                          : const SizedBox.shrink(),
                    ),
                    if (j < columns - 1) SizedBox(width: spacing),
                  ],
                ],
              ),
            ),
          );

          if (end < children.length) {
            rows.add(SizedBox(height: spacing));
          }
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: rows,
        );
      },
    );
  }
}