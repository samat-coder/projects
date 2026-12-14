import 'package:get/get.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';

class AiChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AiChatViewModel>(() => AiChatViewModel());
  }
}
