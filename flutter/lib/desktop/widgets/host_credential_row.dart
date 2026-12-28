import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// A single-action host credential row uses the whole row as its target.
/// Password rows retain independent actions and never reveal/copy on row tap.
class HostCredentialRow extends StatelessWidget {
  const HostCredentialRow({
    super.key,
    required this.label,
    required this.value,
    required this.actions,
    this.emphasize = false,
    this.actionLabel,
    this.onTap,
    this.onDoubleTap,
  });

  final String label;
  final String value;
  final List<Widget> actions;
  final bool emphasize;
  final String? actionLabel;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 38),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 4, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 3,
              child: Text(label,
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor?.withOpacity(0.75),
                  )),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: GestureDetector(
                onDoubleTap: onDoubleTap,
                child: Text(value,
                    style: TextStyle(
                      fontSize: emphasize ? 19 : 16,
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Tooltip(
      message: actionLabel ?? label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: row,
        ),
      ),
    );
  }
}
