import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';

void main() {
  testWidgets('ResponsiveLayout detects mobile breakpoint correctly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    late bool isMobile;
    late bool isTablet;
    late bool isDesktop;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            isMobile = ResponsiveLayout.isMobile(context);
            isTablet = ResponsiveLayout.isTablet(context);
            isDesktop = ResponsiveLayout.isDesktop(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(isMobile, isTrue);
    expect(isTablet, isFalse);
    expect(isDesktop, isFalse);
  });

  testWidgets('ResponsiveLayout detects tablet breakpoint correctly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    late bool isMobile;
    late bool isTablet;
    late bool isDesktop;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            isMobile = ResponsiveLayout.isMobile(context);
            isTablet = ResponsiveLayout.isTablet(context);
            isDesktop = ResponsiveLayout.isDesktop(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(isMobile, isFalse);
    expect(isTablet, isTrue);
    expect(isDesktop, isFalse);
  });

  testWidgets('ResponsiveLayout detects desktop breakpoint correctly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    late bool isMobile;
    late bool isTablet;
    late bool isDesktop;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            isMobile = ResponsiveLayout.isMobile(context);
            isTablet = ResponsiveLayout.isTablet(context);
            isDesktop = ResponsiveLayout.isDesktop(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(isMobile, isFalse);
    expect(isTablet, isFalse);
    expect(isDesktop, isTrue);
  });

  testWidgets('ResponsiveLayout.constrainWidth limits width to maxWidth',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return ResponsiveLayout.constrainWidth(
                context,
                maxWidth: 600,
                child: const SizedBox(key: Key('child_box')),
              );
            },
          ),
        ),
      ),
    );

    final RenderBox renderBox =
        tester.renderObject(find.byKey(const Key('child_box')));
    expect(renderBox.size.width, lessThanOrEqualTo(600));
  });
}
