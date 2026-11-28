import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/controllers/main_shell_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/orders/models/review_prompt.dart';
import '../../../core/orders/order_repository.dart';
import 'review_prompt_gate.dart';
import 'review_prompt_sheet.dart';

/// After a delivery, the next time the customer lands on Home the app asks
/// "How was your order from X?" once (GET /api/orders/review-prompt).
/// [ReviewPromptGate] holds the when-to-ask rules; this wires them to the
/// session, the API and the sheet.
class ReviewPromptService extends GetxService {
  ReviewPromptService({ReviewPromptGate? gate})
      : gate = gate ?? ReviewPromptGate();

  final ReviewPromptGate gate;

  /// Home has to sit still this long before we ask — a customer who opens
  /// the app to jump straight into a store isn't interrupted.
  static const settleDelay = Duration(milliseconds: 1500);

  OrderRepository get _orders => Get.find<OrderRepository>();

  static ReviewPromptService ensure() => Get.isRegistered<ReviewPromptService>()
      ? Get.find<ReviewPromptService>()
      : Get.put(ReviewPromptService(), permanent: true);

  String? get _userKey {
    if (!Get.isRegistered<SessionStore>()) return null;
    final session = Get.find<SessionStore>();
    final token = session.accessToken;
    if (token == null || token.isEmpty) return null;
    return session.user?.id.toString() ?? token;
  }

  bool _hostVisible(BuildContext context) {
    if (!context.mounted) return false;
    return ReviewPromptGate.hostVisible(
      routeIsCurrent: ModalRoute.of(context)?.isCurrent ?? false,
      tabIndex: Get.isRegistered<MainShellController>()
          ? Get.find<MainShellController>().currentIndex.value
          : 0,
      dialogOpen: Get.isDialogOpen ?? false,
      bottomSheetOpen: Get.isBottomSheetOpen ?? false,
    );
  }

  /// Called by [ReviewPromptHost] when Home appears and on app resume.
  Future<void> maybePrompt(BuildContext context) async {
    if (!gate.shouldCheck(
        userKey: _userKey, hostVisible: _hostVisible(context))) {
      return;
    }
    await Future<void>.delayed(settleDelay);
    final userKey = _userKey;
    if (!context.mounted ||
        !gate.shouldCheck(
            userKey: userKey, hostVisible: _hostVisible(context))) {
      return;
    }

    gate.begin(userKey!);
    try {
      final prompt = await _orders.fetchReviewPrompt();
      if (prompt == null || !context.mounted || !_hostVisible(context)) return;

      final result = await ReviewPromptSheet.show(
        context,
        prompt: prompt,
        onSubmit: (stars, comment) => submit(prompt, stars, comment),
      );
      await _handle(result, prompt);
    } catch (_) {
      // Optional nicety: never surface a failure to fetch the prompt.
    } finally {
      gate.end();
    }
  }

  /// Rates the order from the sheet. Null on success (an order that was
  /// already rated — 409 — counts as done), otherwise a message to show.
  Future<String?> submit(ReviewPrompt prompt, int stars, String comment) async {
    try {
      await _orders.rate(prompt.orderId, sellerRating: stars, comment: comment);
      return null;
    } on ApiException catch (error) {
      if (error.statusCode == 409) return null;
      return error.message;
    } catch (_) {
      return l10n.rateFailed;
    }
  }

  Future<void> _handle(ReviewPromptResult result, ReviewPrompt prompt) async {
    switch (result) {
      case ReviewPromptResult.submitted:
        _toast(l10n.rateThanks);
      case ReviewPromptResult.notNow:
        try {
          await _orders.dismissReviewPrompt(prompt.orderId);
        } catch (_) {
          // Asked again next session at worst.
        }
      case ReviewPromptResult.rateItems:
        await AppNav.toRate('${prompt.orderId}');
      case ReviewPromptResult.closed:
        // Swiped away: not a "Not now" — ask again next session.
        break;
    }
  }

  void _toast(String message) {
    RapidToast.show(message);
  }
}

/// Wraps Home (the main shell) and asks [ReviewPromptService] whether to show
/// the review sheet when Home first appears and when the app resumes.
class ReviewPromptHost extends StatefulWidget {
  const ReviewPromptHost({super.key, required this.child});

  final Widget child;

  @override
  State<ReviewPromptHost> createState() => _ReviewPromptHostState();
}

class _ReviewPromptHostState extends State<ReviewPromptHost>
    with WidgetsBindingObserver {
  late final ReviewPromptService _service = ReviewPromptService.ensure();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _service.gate.onBackgrounded();
      case AppLifecycleState.resumed:
        _service.gate.onResumed();
        _check();
      default:
        break;
    }
  }

  void _check() {
    if (mounted) _service.maybePrompt(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
