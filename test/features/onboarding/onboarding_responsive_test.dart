import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/onboarding/onboarding_1_page.dart';
import 'package:flutter_template/features/onboarding/onboarding_2_page.dart';
import 'package:flutter_template/features/onboarding/onboarding_3_page.dart';

void main() {
  const screenSizes = <Size>[
    Size(320, 568),
    Size(375, 812),
    Size(430, 932),
    Size(800, 1200),
  ];
  final pages = <(String, Widget)>[
    ('onboarding 1', const Onboarding1Page()),
    ('onboarding 2', const Onboarding2Page()),
    ('onboarding 3', const Onboarding3Page()),
  ];

  for (final size in screenSizes) {
    for (final (name, page) in pages) {
      testWidgets('$name fits ${size.width}x${size.height}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(MaterialApp(home: page));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Bỏ qua'), findsOneWidget);
        expect(
          find.text(name == 'onboarding 3' ? 'Bắt đầu' : 'Tiếp tục'),
          findsOneWidget,
        );
      });
    }
  }
}
