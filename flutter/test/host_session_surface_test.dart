import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/desktop/widgets/host_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('session controls remain reachable with large text ($brightness)',
        (tester) async {
      var closed = false;
      const name = 'A workstation with a very long display name 工作电脑';
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Builder(builder: (context) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 346,
                  height: 260,
                  child: HostSessionSurface(
                    identity: const HostPeerIdentity(
                      name: name,
                      identifier: 'ID 1234567890123456789',
                      status: 'Connected',
                      statusColor: Colors.green,
                      sessionIcon: Icons.desktop_mac_outlined,
                      duration: Text('00:01:13'),
                    ),
                    permissions: Column(children: [
                      for (var n = 0; n < 6; n++)
                        HostPermissionItem(
                            label: 'Remote permission $n',
                            active: n.isEven,
                            onPressed: null),
                    ]),
                    controls: TextButton(
                      onPressed: () => closed = true,
                      child: const Text('Disconnect'),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ));
      final peerName = tester.widget<Text>(find.text(name));
      expect(peerName.maxLines, 1);
      expect(peerName.overflow, TextOverflow.ellipsis);
      expect(find.text('00:01:13'), findsOneWidget);
      final sessionIcon =
          tester.widget<Icon>(find.byIcon(Icons.desktop_mac_outlined));
      expect(sessionIcon.size, 24);
      final action = find.widgetWithText(TextButton, 'Disconnect');
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pump();
      expect(closed, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('permission row supports keyboard and full-width click',
      (tester) async {
    var requests = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 300,
          child: Column(
            children: [
              HostPermissionItem(
                  label: 'Keyboard', active: true, onPressed: () => requests++),
              const HostPermissionItem(
                  label: 'Read only', active: false, onPressed: null),
            ],
          ),
        ),
      ),
    ));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(requests, 1);
    final row = tester.getRect(find.byType(HostPermissionItem).first);
    await tester.tapAt(Offset(row.right - 4, row.center.dy));
    expect(requests, 2);
    await tester.tap(find.text('Read only'));
    expect(requests, 2);
    expect(row.height, greaterThanOrEqualTo(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('permission rows respect read-only policy and retain state',
      (tester) async {
    var requests = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          HostPermissionItem(
              label: 'Keyboard', active: true, onPressed: () => requests++),
          const HostPermissionItem(
              label: 'Clipboard', active: false, onPressed: null),
        ]),
      ),
    ));
    expect(find.byIcon(Icons.check_box), findsOneWidget);
    expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
    await tester.tap(find.text('Keyboard'));
    await tester.tap(find.text('Clipboard'));
    expect(requests, 1);
    // Only authoritative model data can change what the user sees.
    expect(find.byIcon(Icons.check_box), findsOneWidget);
  });
}
