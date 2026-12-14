import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:vibetalk/messagescreen.dart';
import 'package:vibetalk/profile.dart';
import 'package:vibetalk/signin.dart';

class MyHomeScreen extends StatefulWidget {
  User? user;
  MyHomeScreen({super.key, required this.user});

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen> {
  List<DocumentSnapshot>? allusers = [];
  List<DocumentSnapshot>? filtereduser;
  final TextEditingController _searchcontroller = TextEditingController();
  String? username;
  String? profilePic;

  static const Color _primaryBlue = Color(0xFF2563EB);
  static const Color _primaryIndigo = Color(0xFF4F46E5);
  static const Color _surfaceBg = Color(0xFFF4F6FB);
  static const Color _textDark = Color(0xFF0F172A);
  static const Color _textMuted = Color(0xFF64748B);

  Future<void> getUserInfo() async {
    var document = await FirebaseFirestore.instance
        .collection("Person")
        .doc(widget.user!.uid)
        .get();

    if (!mounted) return;
    final data = document.data();
    setState(() {
      username = data?["username"]?.toString();
      profilePic = data?["profilePic"]?.toString();
    });
  }

  void usersearch(String keyword) {
    setState(() {
      if (keyword.trim().isEmpty) {
        filtereduser = List.from(allusers ?? []);
      } else {
        final query = keyword.trim().toLowerCase();
        filtereduser = (allusers ?? []).where((user) {
          final data = user.data() as Map<String, dynamic>?;
          final name = (data?["username"] ?? "").toString().toLowerCase();
          return name.contains(query);
        }).toList();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    getUserInfo();
  }

  @override
  void dispose() {
    _searchcontroller.dispose();
    super.dispose();
  }

  String _safeField(DocumentSnapshot doc, String key, [String fallback = ""]) {
    final data = doc.data() as Map<String, dynamic>?;
    final value = data?[key];
    if (value == null) return fallback;
    return value.toString();
  }

  void _openChat(DocumentSnapshot userDoc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => mymessagescreen(usersnapshop: userDoc),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyProfileScreen(user: widget.user!),
      ),
    );
  }

  void _logout() {
    FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MySignINScreen(),
      ),
    );
  }

  Widget _buildAvatar({
    required String imageUrl,
    required String name,
    double size = 54,
  }) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : "?";

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [_primaryBlue, _primaryIndigo],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryBlue.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2.2),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(1.5),
        child: ClipOval(
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  errorBuilder: (context, error, stackTrace) =>
                      _avatarFallback(initial, size),
                )
              : _avatarFallback(initial, size),
        ),
      ),
    );
  }

  Widget _avatarFallback(String initial, double size) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFE0E7FF),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: _primaryIndigo,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.38,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final displayName = username ?? "Loading...";

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryBlue, _primaryIndigo],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x282563EB),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _openProfile,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.7),
                          width: 1.8,
                        ),
                      ),
                      child: ClipOval(
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: (profilePic != null && profilePic!.isNotEmpty)
                              ? Image.network(
                                  profilePic!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _headerAvatarFallback(displayName),
                                )
                              : _headerAvatarFallback(displayName),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "VibeTalk",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      offset: const Offset(0, 48),
                      onSelected: (value) {
                        if (value == "profile") {
                          _openProfile();
                        } else if (value == "logout") {
                          _logout();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "profile",
                          child: Row(
                            children: [
                              Icon(Icons.person_outline_rounded,
                                  color: _primaryBlue, size: 20),
                              SizedBox(width: 10),
                              Text(
                                "Profile",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "logout",
                          child: Row(
                            children: [
                              Icon(Icons.logout_rounded,
                                  color: Colors.redAccent, size: 20),
                              SizedBox(width: 10),
                              Text(
                                "Logout",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchcontroller,
                  onChanged: usersearch,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: "Who do you want to talk to?",
                    hintStyle: const TextStyle(
                      color: _textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: _primaryBlue,
                      size: 22,
                    ),
                    suffixIcon: _searchcontroller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: _textMuted,
                              size: 20,
                            ),
                            onPressed: () {
                              _searchcontroller.clear();
                              usersearch("");
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerAvatarFallback(String name) {
    final initial =
        (name.isNotEmpty && name != "Loading...") ? name[0].toUpperCase() : "V";
    return Container(
      color: Colors.white.withValues(alpha: 0.22),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildQuickConnectRow(List<DocumentSnapshot> users) {
    if (users.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            "Quick Connect",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final doc = users[index];
              final name = _safeField(doc, "username", "User");
              final pic = _safeField(doc, "profilePic");
              final firstName = name.split(" ").first;

              return GestureDetector(
                onTap: () => _openChat(doc),
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      _buildAvatar(
                        imageUrl: pic,
                        name: name,
                        size: 58,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        firstName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(DocumentSnapshot doc) {
    final name = _safeField(doc, "username", "Unknown");
    final pic = _safeField(doc, "profilePic");
    final city = _safeField(doc, "city");

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openChat(doc),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE8ECF4)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildAvatar(
                  imageUrl: pic,
                  name: name,
                  size: 56,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            city.isNotEmpty
                                ? Icons.location_on_outlined
                                : Icons.chat_bubble_outline_rounded,
                            size: 14,
                            color: _textMuted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              city.isNotEmpty
                                  ? city
                                  : "Tap to start chatting",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.chat_rounded,
                    color: _primaryBlue,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool isSearching}) {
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
              child: Icon(
                isSearching
                    ? Icons.search_off_rounded
                    : Icons.people_outline_rounded,
                size: 42,
                color: _primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isSearching ? "No matching people found" : "No users available yet",
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSearching
                  ? "Try searching with a different name."
                  : "When others join VibeTalk, they will appear here.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: _textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceBg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection("Person").snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        "Something went wrong: ${snapshot.error}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _textMuted),
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: _primaryBlue),
                        SizedBox(height: 12),
                        Text(
                          "Loading conversations...",
                          style: TextStyle(
                            color: _textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                allusers = snapshot.data!.docs
                    .where((element) => element.id != widget.user!.uid)
                    .toList();

                final query = _searchcontroller.text.trim().toLowerCase();
                if (query.isEmpty) {
                  filtereduser = List.from(allusers!);
                } else {
                  filtereduser = allusers!.where((user) {
                    final name =
                        _safeField(user, "username").toLowerCase();
                    return name.contains(query);
                  }).toList();
                }

                final usersToShow = filtereduser ?? [];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (query.isEmpty) _buildQuickConnectRow(allusers!),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Messages",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _primaryBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${usersToShow.length} ${usersToShow.length == 1 ? 'person' : 'people'}",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: usersToShow.isEmpty
                          ? _buildEmptyState(isSearching: query.isNotEmpty)
                          : ListView.builder(
                              padding: const EdgeInsets.only(top: 4, bottom: 20),
                              itemCount: usersToShow.length,
                              itemBuilder: (context, index) {
                                return _buildUserCard(usersToShow[index]);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
