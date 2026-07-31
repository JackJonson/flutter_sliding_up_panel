import 'package:flutter/material.dart';
import 'package:flutter_sliding_up_panel/flutter_sliding_up_panel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group(SlidingUpPanelWidget, () {
    testWidgets(
      'should not dispose an animation controller supplied by its parent',
      (tester) async {
        final animationController = AnimationController(vsync: tester);
        final panelController = SlidingUpPanelController();

        await tester.pumpWidget(
          MaterialApp(
            home: SlidingUpPanelWidget(
              controlHeight: 100,
              panelController: panelController,
              animationController: animationController,
              child: const SizedBox.expand(),
            ),
          ),
        );
        await tester.pump();

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pump();

        expect(() => animationController.value = 0.5, returnsNormally);
        expect(tester.takeException(), isNull);

        animationController.dispose();
        panelController.dispose();
      },
    );

    testWidgets(
      'should stop responding to panel commands after it is removed',
      (tester) async {
        final animationController = AnimationController(vsync: tester);
        final panelController = SlidingUpPanelController();

        await tester.pumpWidget(
          MaterialApp(
            home: SlidingUpPanelWidget(
              controlHeight: 100,
              panelController: panelController,
              animationController: animationController,
              child: const SizedBox.expand(),
            ),
          ),
        );
        await tester.pump();
        final valueBeforeRemoval = animationController.value;

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        panelController.expand();
        await tester.pump(_testAnimationDuration);

        expect(animationController.value, valueBeforeRemoval);
        expect(tester.takeException(), isNull);

        animationController.dispose();
        panelController.dispose();
      },
    );

    testWidgets(
      'should transfer its listener when the panel controller changes',
      (tester) async {
        final animationController = AnimationController(vsync: tester);
        final oldPanelController = SlidingUpPanelController();
        final newPanelController = SlidingUpPanelController();
        final activePanelController = ValueNotifier(oldPanelController);
        final reportedStatuses = <SlidingUpPanelStatus>[];

        await tester.pumpWidget(
          MaterialApp(
            home: ValueListenableBuilder(
              valueListenable: activePanelController,
              builder: (context, panelController, child) {
                return SlidingUpPanelWidget(
                  controlHeight: 100,
                  panelController: panelController,
                  animationController: animationController,
                  onStatusChanged: reportedStatuses.add,
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        );
        await tester.pump();
        activePanelController.value = newPanelController;
        await tester.pump();
        final valueAfterControllerChange = animationController.value;
        reportedStatuses.clear();

        oldPanelController.expand();
        await tester.pump();
        expect(animationController.value, valueAfterControllerChange);
        expect(reportedStatuses, isEmpty);

        newPanelController.expand();
        expect(reportedStatuses, isNotEmpty);
        expect(reportedStatuses, everyElement(SlidingUpPanelStatus.expanded));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        animationController.dispose();
        activePanelController.dispose();
        oldPanelController.dispose();
        newPanelController.dispose();
      },
    );
  });
}

const _testAnimationDuration = Duration(milliseconds: 500);
