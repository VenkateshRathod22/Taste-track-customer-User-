import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/messages_controller.dart';

class MessagesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(MessagesController.new);
  }
}

/// One controller per chat page, tagged like ProductDetailBinding: a chat
/// push for conversation B opened on top of chat A must not delete A's
/// controller (its composer is still mounted underneath). Each push gets its
/// own fresh controller, so B never shows A's messages either.
class ChatBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'chat-${_seq++}';
    Get.put(ChatController(), tag: lastTag);
  }
}
