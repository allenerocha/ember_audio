// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Mixtape SegmentedButton layout tests across locales', () {
    const testCases = [
      {'cloud': 'Cloud', 'badge': 'EMBER PRO', 'wifi': 'Local Wi-Fi'},
      {'cloud': 'クラウド', 'badge': 'EMBER PRO', 'wifi': 'ローカルWi-Fi'},
      {'cloud': 'クラウド', 'badge': 'セルフホスト', 'wifi': 'ローカルWi-Fi'},
      {'cloud': 'Cloud', 'badge': 'SELF-HOSTED', 'wifi': 'Lokales WLAN'},
      {'cloud': 'Облако', 'badge': 'СВОЙ СЕРВЕР', 'wifi': 'Локальный Wi-Fi'},
      {'cloud': '云端', 'badge': '自建服务器', 'wifi': '本地Wi-Fi'},
      {'cloud': 'Nube', 'badge': 'AUTOHOSPEDADO', 'wifi': 'Wi-Fi local'},
    ];

    const screenWidths = [320.0, 360.0, 375.0, 393.0];

    for (final width in screenWidths) {
      for (final tc in testCases) {
        testWidgets(
          'Width ${width}px fits ${tc['cloud']} + ${tc['badge']} without overflow',
          (tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: width,
                      child: SegmentedButton<bool>(
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 6),
                          ),
                        ),
                        segments: [
                          ButtonSegment<bool>(
                            value: true,
                            icon: const Icon(Icons.cloud_outlined),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(tc['cloud']!),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      tc['badge']!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ButtonSegment<bool>(
                            value: false,
                            icon: const Icon(Icons.wifi),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(tc['wifi']!),
                            ),
                          ),
                        ],
                        selected: const {true},
                        onSelectionChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            );

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
