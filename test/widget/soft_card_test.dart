
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kebiasaanku/utils/app_colors.dart';
import 'package:kebiasaanku/widgets/soft_card.dart';

void main() {
  group('SoftCard Widget Test', () {

    // TEST 1: Memastikan konten ditampilkan.
    testWidgets(
      'SoftCard menampilkan konten dengan benar',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SoftCard(
                child: Text('KebiasaanKu'),
              ),
            ),
          ),
        );

        expect(find.text('KebiasaanKu'), findsOneWidget);
      },
    );

    // TEST 2: Memastikan fungsi onTap berjalan.
    testWidgets(
      'SoftCard menjalankan callback ketika ditekan',
      (WidgetTester tester) async {
        bool isTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SoftCard(
                onTap: () {
                  isTapped = true;
                },
                child: const Text('Tekan Saya'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Tekan Saya'));

        expect(isTapped, isTrue);
      },
    );

    // TEST 3: Memastikan warna menyesuaikan mode gelap.
    testWidgets(
      'SoftCard menggunakan warna darkSurface pada dark mode',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const Scaffold(
              body: SoftCard(
                child: Text('Dark Mode'),
              ),
            ),
          ),
        );

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(SoftCard),
            matching: find.byType(Container),
          ).first,
        );

        final decoration = container.decoration as BoxDecoration;

        expect(decoration.color, AppColors.darkSurface);
      },
    );

    // TEST 4: Memastikan radius dan padding dapat diatur.
    testWidgets(
      'SoftCard menggunakan radius dan padding khusus',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SoftCard(
                radius: 30,
                padding: EdgeInsets.all(24),
                child: Text('Custom Card'),
              ),
            ),
          ),
        );

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(SoftCard),
            matching: find.byType(Container),
          ).first,
        );

        final decoration = container.decoration as BoxDecoration;

        expect(
          decoration.borderRadius,
          BorderRadius.circular(30),
        );

        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Padding &&
                widget.padding == const EdgeInsets.all(24),
          ),
          findsOneWidget,
        );
      },
    );

  });
}
