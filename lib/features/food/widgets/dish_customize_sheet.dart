import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../controllers/dish_customize_controller.dart';
import '../screens/dish_customize_screen.dart';
import 'food_colors.dart';

/// Modal dish customize sheet — rounded top, scrim, ~88% height.
abstract final class DishCustomizeSheet {
  static int _seq = 0;

  static Future<void> show(String id) async {
    // Tagged per sheet (like the dish route's binding), so nothing else's
    // controller is ever deleted to make room for this one.
    final tag = 'dish-sheet-${_seq++}';
    final controller = DishCustomizeController(dishId: id);
    Get.put(controller, tag: tag);

    await Get.bottomSheet<void>(
      _DishCustomizeSheetHost(controller: controller),
      isScrollControlled: true,
      ignoreSafeArea: false,
      enableDrag: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
    );

    // Delete after the sheet subtree (and its Obx listeners) has disposed.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<DishCustomizeController>(tag: tag)) {
        Get.delete<DishCustomizeController>(tag: tag, force: true);
      }
    });
  }
}

class _DishCustomizeSheetHost extends StatelessWidget {
  const _DishCustomizeSheetHost({required this.controller});

  final DishCustomizeController controller;

  static const _radius = 24.0;
  static const _maxHeightFactor = 0.88;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final height = (media.size.height * _maxHeightFactor)
        .clamp(0.0, media.size.height - keyboard);

    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: height,
        child: Material(
          color: FoodColors.surface,
          clipBehavior: Clip.antiAlias,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(_radius),
          ),
          child: DishCustomizeScreen(
            controller: controller,
            asSheet: true,
          ),
        ),
      ),
    );
  }
}
