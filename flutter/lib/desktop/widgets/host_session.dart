// Presentation only. Authorization and permission policy stay in the CM.
import 'package:flutter/material.dart';

const hostSessionBlue = Color(0xFF0071FF);
// The official blue is the accent; the slightly darker fill keeps white
// labels legible on both system appearances.
const hostSessionActionBlue = Color(0xFF0066E8);

class HostSessionSurface extends StatelessWidget {
  const HostSessionSurface({
    super.key,
    required this.identity,
    this.permissions,
    required this.controls,
  });

  final Widget identity;
  final Widget? permissions;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rule = dark ? const Color(0xFF393A42) : const Color(0xFFDFE1E5);
    return ColoredBox(
      color: dark ? const Color(0xFF18191E) : Colors.white,
      child: LayoutBuilder(builder: (context, constraints) {
        // Keep the controls at the bottom for ordinary sessions. At larger
        // text scales (or with extra voice controls), scroll the whole panel.
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      identity,
                      if (permissions != null) ...[
                        const SizedBox(height: 12),
                        Divider(height: 1, color: rule),
                        const SizedBox(height: 8),
                        permissions!,
                      ],
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF24252B)
                        : const Color(0xFFF7F8FA),
                    border: Border(top: BorderSide(color: rule)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: controls,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class HostPeerIdentity extends StatelessWidget {
  const HostPeerIdentity({
    super.key,
    required this.name,
    required this.identifier,
    required this.status,
    required this.statusColor,
    required this.sessionIcon,
    this.detail,
    this.duration,
  });

  final String name, identifier, status;
  final Color statusColor;
  final IconData sessionIcon;
  final String? detail;
  final Widget? duration;

  Widget _line(String text, TextStyle style) => Tooltip(
        message: text,
        child: Text(text,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
      );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final secondary = dark ? const Color(0xFFB9BAC4) : const Color(0xFF535663);
    final small = TextStyle(fontSize: 12, color: secondary);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Icon(
            sessionIcon,
            size: 24,
            color: dark ? const Color(0xFF80B7FF) : hostSessionBlue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _line(name,
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            _line(identifier, small),
          ]),
        ),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Icon(Icons.circle, size: 7, color: statusColor),
        const SizedBox(width: 6),
        Expanded(child: Text(status, style: small)),
        if (duration != null) ...[
          const SizedBox(width: 8),
          DefaultTextStyle(style: small, child: duration!),
        ],
      ]),
      if (detail != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(detail!, style: small),
        ),
    ]);
  }
}

class HostPermissionItem extends StatelessWidget {
  const HostPermissionItem({
    super.key,
    required this.label,
    required this.active,
    required this.onPressed,
  });

  final String label;
  final bool active;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = active
        ? (dark ? const Color(0xFF80B7FF) : const Color(0xFF065FBF))
        : Theme.of(context).hintColor;
    return Semantics(
      label: label,
      checked: active,
      enabled: onPressed != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30),
            child: ExcludeSemantics(
              child: Row(children: [
                Icon(active ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 16, color: tint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label, style: const TextStyle(fontSize: 12.5)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
