import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('generate launcher icon', (tester) async {
    const boundaryKey = ValueKey('launcher-icon-boundary');

    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF080C14),
          body: Center(
            child: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox(
                width: 1024,
                height: 1024,
                child: Stack(
                  children: [
                    Container(color: const Color(0xFF080C14)),
                    Center(
                      child: Container(
                        width: 848,
                        height: 848,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0FE),
                          borderRadius: BorderRadius.circular(180),
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          '66dc954f06db0a58c19150fd_m-kopa-navlogo.svg',
                          width: 520,
                          height: 122,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byKey(boundaryKey),
      matchesGoldenFile('goldens/mkopa_launcher_source.png'),
    );
  });
}
