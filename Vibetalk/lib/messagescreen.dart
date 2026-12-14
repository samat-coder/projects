import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class mymessagescreen extends StatefulWidget {
  final DocumentSnapshot<Object?> usersnapshop;
  const mymessagescreen({super.key, required this.usersnapshop});

  @override
  State<mymessagescreen> createState() => _mymessagescreenState();
}

class _mymessagescreenState extends State<mymessagescreen> {
  final TextEditingController _msgcontroller = TextEditingController();

  static const Color _primaryBlue = Color(0xFF2563EB);
  static const Color _primaryIndigo = Color(0xFF4F46E5);
  static const Color _surfaceBg = Color(0xFFF4F6FB);
  static const Color _textDark = Color(0xFF0F172A);
  static const Color _textMuted = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    print(
        "------->>>> Sender ID   :: ${FirebaseAuth.instance.currentUser!.uid}");
    print("------->>>> Receiver ID :: ${widget.usersnapshop.id}");
  }

  @override
  void dispose() {
    _msgcontroller.dispose();
    super.dispose();
  }

  String _safeField(String key, [String fallback = ""]) {
    final data = widget.usersnapshop.data() as Map<String, dynamic>?;
    final value = data?[key];
    if (value == null) return fallback;
    return value.toString();
  }

  String formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    String formattedTime = DateFormat.jm().format(dateTime);
    String formattedDate = DateFormat.MMMd().format(dateTime);
    return '$formattedDate · $formattedTime';
  }

  void _sendMessage() {
    String messagetext = _msgcontroller.text.trim();
    if (messagetext.isNotEmpty) {
      FirebaseFirestore.instance.collection("chat").add({
        "sender": FirebaseAuth.instance.currentUser!.uid,
        "receiver": widget.usersnapshop.id,
        "message": messagetext,
        "timestamp": DateTime.now(),
      });
      _msgcontroller.clear();
    }
  }

  Widget _buildAvatar({
    required String imageUrl,
    required String name,
    double size = 42,
    bool lightRing = false,
  }) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : "?";

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: lightRing
              ? Colors.white.withValues(alpha: 0.75)
              : _primaryBlue.withValues(alpha: 0.25),
          width: 1.8,
        ),
      ),
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (context, error, stackTrace) =>
                    _avatarFallback(initial, size, lightRing: lightRing),
              )
            : _avatarFallback(initial, size, lightRing: lightRing),
      ),
    );
  }

  Widget _avatarFallback(String initial, double size,
      {bool lightRing = false}) {
    return Container(
      width: size,
      height: size,
      color: lightRing
          ? Colors.white.withValues(alpha: 0.22)
          : const Color(0xFFE0E7FF),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: lightRing ? Colors.white : _primaryIndigo,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.4,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final receiverName = _safeField("username", "Chat");
    final receiverPic = _safeField("profilePic");
    final receiverCity = _safeField("city");

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryBlue, _primaryIndigo],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x282563EB),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 18, 14),
          child: Row(
            children: [
              Material(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(context),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _buildAvatar(
                imageUrl: receiverPic,
                name: receiverName,
                size: 44,
                lightRing: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receiverName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (receiverCity.isNotEmpty) ...[
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                          const SizedBox(width: 3),
                        ],
                        Expanded(
                          child: Text(
                            receiverCity.isNotEmpty
                                ? receiverCity
                                : "VibeTalk Chat",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble({
    required String text,
    required Timestamp? timestamp,
    required bool isSender,
    required String receiverName,
    required String receiverPic,
  }) {
    final timeLabel = timestamp != null ? formatTimestamp(timestamp) : "";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Row(
        mainAxisAlignment:
            isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isSender) ...[
            _buildAvatar(
              imageUrl: receiverPic,
              name: receiverName,
              size: 32,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.74,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  gradient: isSender
                      ? const LinearGradient(
                          colors: [_primaryBlue, _primaryIndigo],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isSender ? null : Colors.white,
                  border: isSender
                      ? null
                      : Border.all(color: const Color(0xFFE8ECF4)),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isSender ? 18 : 4),
                    bottomRight: Radius.circular(isSender ? 4 : 18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSender
                          ? _primaryBlue.withValues(alpha: 0.2)
                          : const Color(0xFF0F172A).withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: isSender
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: TextStyle(
                        color: isSender ? Colors.white : _textDark,
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (timeLabel.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        timeLabel,
                        style: TextStyle(
                          color: isSender
                              ? Colors.white.withValues(alpha: 0.76)
                              : _textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChatState(String receiverName) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _primaryBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 40,
                color: _primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Say hello to $receiverName!",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "No messages yet. Start the conversation below.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: _textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _surfaceBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _msgcontroller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: const InputDecoration(
                    hintText: "Type message here...",
                    hintStyle: TextStyle(
                      color: _textMuted,
                      fontSize: 14.5,
                      fontWeight: FontWeight.normal,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_primaryBlue, _primaryIndigo],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _primaryBlue.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _sendMessage,
                  child: const Padding(
                    padding: EdgeInsets.all(13),
                    child: Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final receiverName = _safeField("username", "User");
    final receiverPic = _safeField("profilePic");

    return Scaffold(
      backgroundColor: _surfaceBg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("chat")
                  .where("receiver", isEqualTo: currentUserId)
                  .where("sender", isEqualTo: widget.usersnapshop.id)
                  .orderBy("timestamp", descending: true)
                  .snapshots(),
              builder: (context, sendersnapshot) {
                if (sendersnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryBlue),
                  );
                }
                if (sendersnapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        "Error: ${sendersnapshot.error}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _textMuted),
                      ),
                    ),
                  );
                }
                var sendermessage = sendersnapshot.data?.docs ?? [];

                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("chat")
                      .where("sender", isEqualTo: currentUserId)
                      .where("receiver", isEqualTo: widget.usersnapshop.id)
                      .orderBy("timestamp", descending: true)
                      .snapshots(),
                  builder: (context, receiversnapshot) {
                    if (receiversnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: _primaryBlue),
                      );
                    }
                    if (receiversnapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            "Error: ${receiversnapshot.error}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _textMuted),
                          ),
                        ),
                      );
                    }

                    var receivermessage = receiversnapshot.data?.docs ?? [];
                    var allmessages = [...sendermessage, ...receivermessage];

                    if (allmessages.isEmpty) {
                      return _buildEmptyChatState(receiverName);
                    }

                    allmessages.sort(
                      (a, b) => (a["timestamp"] as Timestamp)
                          .compareTo(b["timestamp"] as Timestamp),
                    );
                    final reversedMessages = allmessages.reversed.toList();

                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      itemCount: reversedMessages.length,
                      itemBuilder: (context, index) {
                        var message = reversedMessages[index];
                        String senderId = message["sender"];
                        bool currentUserIsSender = senderId == currentUserId;

                        return _buildMessageBubble(
                          text: (message["message"] ?? "").toString(),
                          timestamp: message["timestamp"] as Timestamp?,
                          isSender: currentUserIsSender,
                          receiverName: receiverName,
                          receiverPic: receiverPic,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }
}
