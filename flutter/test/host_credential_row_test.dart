import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/widgets/host_credential_row.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('ID row is one copy target ($brightness)', (tester) async {
      var copies = 0;
      var reveals = 0;
      var refreshes = 0;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: SizedBox(
            width: 346,
            child: Column(
              children: [
                HostCredentialRow(
                  label: 'Device ID',
                  value: '123 456 789',
                  emphasize: true,
                  actionLabel: 'Copy to clipboard',
                  onTap: () => copies++,
                  actions: const [
                    SizedBox(width: 34, height: 38,
                        child: Icon(Icons.content_copy_outlined)),
                  ],
                ),
                HostCredentialRow(
                  label: 'Temporary password',
                  value: '••••••',
                  actions: [
                    IconButton(
                      onPressed: () => reveals++,
                      icon: const Icon(Icons.visibility_outlined),
                    ),
                    IconButton(
                      onPressed: () => refreshes++,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Device ID'));
      await tester.tap(find.text('123 456 789'));
      await tester.tap(find.byIcon(Icons.content_copy_outlined));
      expect(copies, 3);
      await tester.tap(find.text('Temporary password'));
      expect(reveals, 0);
      expect(refreshes, 0);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.tap(find.byIcon(Icons.refresh));
      expect(reveals, 1);
      expect(refreshes, 1);
      expect(copies, 3);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('long labels and large text do not overflow', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2)),
          child: const SizedBox(
            width: 346,
            child: HostCredentialRow(
              label: 'Long translated device identification',
              value: '123 456 789 012',
              emphasize: true,
              actions: [SizedBox(width: 34, child: Icon(Icons.copy))],
            ),
          ),
        )),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
