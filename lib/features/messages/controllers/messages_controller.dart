import 'package:get/get.dart';

import '../../../core/chat/chat_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../notifications/data/inbox_controller.dart';
import '../models/chat_models.dart';

class MessagesController extends GetxController {
  final query = ''.obs;
  final threads = <ChatThread>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;

  ChatRepository get _chat => Get.find<ChatRepository>();

  List<ChatThread> get filteredThreads {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return threads.toList(growable: false);

    final strings = l10n;
    return threads.where((thread) {
      final name = thread.displayName(strings).toLowerCase();
      return name.contains(q) ||
          thread.preview.toLowerCase().contains(q) ||
          thread.orderTag(strings).toLowerCase().contains(q);
    }).toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void updateQuery(String value) => query.value = value;

  /// Opens a thread and, once the customer comes back, refreshes the list so
  /// its unread badge (and the preview) is current.
  Future<void> open(ChatThread thread) async {
    await AppNav.toChat(thread.id);
    await load(quiet: true);
  }

  Future<void> load({bool quiet = false}) async {
    if (!quiet) {
      isLoading.value = true;
      error.value = '';
    }

    try {
      final list = await _chat.fetchConversations();
      threads.assignAll(list);
      error.value = '';
      // Keep the profile / home "Messages" badge in step with this list.
      if (Get.isRegistered<InboxController>()) {
        Get.find<InboxController>().unreadMessages.value =
            list.fold<int>(0, (sum, t) => sum + t.unreadCount);
      }
    } on ApiException catch (e) {
      if (!quiet) error.value = e.message;
    } catch (_) {
      if (!quiet) error.value = l10n.common2NetworkError;
    } finally {
      isLoading.value = false;
    }
  }
}
