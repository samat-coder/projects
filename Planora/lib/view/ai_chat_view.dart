import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AiChatView extends GetView<AiChatViewModel> {
  const AiChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: _buildChatDrawer(),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildQuickSuggestions(),
          _buildInputBar(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: false,
      leading: Builder(
        builder: (context) => Padding(
          padding: EdgeInsets.all(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Scaffold.of(context).openDrawer(),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Icon(Icons.menu_rounded, color: AppColors.darkText),
            ),
          ),
        ),
      ),
      title: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.currentSessionTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Obx(
          () => Container(
            margin: EdgeInsets.only(right: 8),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: controller.isLoading.value ? Colors.orange : Colors.green,
              shape: BoxShape.circle,
            ),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Chat options',
          icon: Icon(Icons.more_vert_rounded, color: AppColors.darkText),
          color: AppColors.surface,
          onSelected: (value) {
            if (value == 'clear') {
              _confirmClearHistory();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_sweep_rounded,
                    color: AppColors.darkText,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Clear chat history',
                    style: TextStyle(color: AppColors.darkText, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildChatDrawer() {
    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF3928D8), Color(0xFF6C63FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Chat History',
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'New chat',
                    onPressed: () {
                      Get.back();
                      controller.startNewChat();
                    },
                    icon: Icon(
                      Icons.add_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: AppColors.borderLight, height: 1),
            Expanded(
              child: Obx(() {
                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  itemCount: controller.sessions.length,
                  itemBuilder: (context, index) {
                    final session = controller.sessions[index];
                    final isActive =
                        session.id == controller.currentSessionId.value;
                    return _buildSessionTile(session, isActive);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTile(ChatSession session, bool isActive) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.25)
              : Colors.transparent,
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.only(left: 12, right: 4),
        minLeadingWidth: 28,
        leading: Icon(
          isActive
              ? Icons.chat_bubble_rounded
              : Icons.chat_bubble_outline_rounded,
          color: isActive ? AppColors.primary : AppColors.softText,
          size: 20,
        ),
        // title: Text(
        //   session.title,
        //   maxLines: 1,
        //   overflow: TextOverflow.ellipsis,
        //   style: TextStyle(
        //     color: isActive ? AppColors.primary : AppColors.darkText,
        //     fontSize: 14,
        //     fontWeight: FontWeight.w700,
        //   ),
        // ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 2),
            Text(
              session.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.darkText, fontSize: 12),
            ),
            SizedBox(height: 3),
            Text(
              '${session.userMessageCount} messages • ${DateFormat('MMM d, h:mm a').format(session.updatedAt)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.softText, fontSize: 10),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'Delete chat',
          icon: Icon(
            Icons.delete_outline_rounded,
            color: AppColors.softText,
            size: 19,
          ),
          onPressed: () => _confirmDeleteSession(session.id, closeDrawer: true),
        ),
        onTap: () {
          Get.back();
          controller.switchSession(session.id);
        },
      ),
    );
  }

  void _confirmClearHistory() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Clear chat history?',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Is conversation ke saved messages delete ho jayenge.',
          style: TextStyle(color: AppColors.softText, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: TextStyle(color: AppColors.softText)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.clearHistory();
            },
            child: Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  void _confirmDeleteSession(String sessionId, {bool closeDrawer = false}) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Delete chat?',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Yeh chat history list se permanently remove ho jayegi.',
          style: TextStyle(color: AppColors.softText, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: TextStyle(color: AppColors.softText)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              if (closeDrawer) {
                Get.back();
              }
              controller.deleteSession(sessionId);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  Widget _buildMessageList() {
    return Obx(() {
      int count = controller.messages.length;
      if (controller.isLoading.value) count++;

      return ListView.builder(
        controller: controller.scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: count,
        itemBuilder: (context, index) {
          if (index == controller.messages.length) {
            return _buildTypingIndicator();
          }
          final msg = controller.messages[index];
          return _buildMessageBubble(msg);
        },
      );
    });
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3928D8), Color(0xFF6C63FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.auto_awesome, color: Colors.white, size: 16),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.borderLight),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_buildDot(0), _buildDot(1), _buildDot(2)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return Container(
          margin: EdgeInsets.symmetric(horizontal: 2),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .scaleXY(
          begin: 0.8,
          end: 1.2,
          duration: 600.ms,
          delay: (index * 200).ms,
          curve: Curves.easeInOut,
        )
        .fadeIn(duration: 600.ms, delay: (index * 200).ms);
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.isUser;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              margin: EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3928D8), Color(0xFF6C63FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.primary : AppColors.surface,
                    border: isUser
                        ? null
                        : Border.all(color: AppColors.borderLight),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isUser
                            ? AppColors.primary.withValues(alpha: 0.3)
                            : Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : AppColors.darkText,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  DateFormat('h:mm a').format(msg.time),
                  style: TextStyle(color: AppColors.softText, fontSize: 10),
                ),
              ],
            ),
          ),
          if (isUser) SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildQuickSuggestions() {
    final suggestions = [
      '📋 Aaj ke tasks',
      '➕ Reminder add karo',
      '📊 Productivity score',
      '⏰ Upcoming events',
    ];

    return Obx(() {
      if (controller.messages.length > 2) return SizedBox.shrink();
      return SizedBox(
        height: 44,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          itemCount: suggestions.length,
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => controller.sendMessage(suggestions[i]),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                suggestions[i],
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
              ),
              child: TextField(
                controller: controller.textController,
                style: TextStyle(color: AppColors.darkText, fontSize: 14),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (text) => controller.sendMessage(text),
                decoration: InputDecoration(
                  hintText: 'type here...',
                  hintStyle: TextStyle(color: AppColors.softText, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Obx(
            () => GestureDetector(
              onTap: () => controller.toggleListening(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: controller.isListening.value
                      ? Colors.red.withValues(alpha: 0.1)
                      : AppColors.elevatedSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: controller.isListening.value
                        ? Colors.red.withValues(alpha: 0.5)
                        : AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
                child: Icon(
                  controller.isListening.value
                      ? Icons.mic_rounded
                      : Icons.mic_none_rounded,
                  color: controller.isListening.value
                      ? Colors.red
                      : AppColors.primary,
                  size: 22,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Obx(
            () => GestureDetector(
              onTap: controller.isLoading.value
                  ? null
                  : () =>
                        controller.sendMessage(controller.textController.text),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: controller.isLoading.value
                        ? [Colors.grey.shade400, Colors.grey.shade300]
                        : [Color(0xFF3928D8), Color(0xFF6C63FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: controller.isLoading.value
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                ),
                child: controller.isLoading.value
                    ? Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
