import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/user_role.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/profile_quick_view.dart';

class ChatScreen extends StatefulWidget {
  final int chatId;
  final String otherUserName;
  final UserRole myRole;
  final int myId;
  final int? otherUserId;
  final String? otherUserImage;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUserName,
    required this.myRole,
    required this.myId,
    this.otherUserId,
    this.otherUserImage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<dynamic> _messages = [];
  Timer? _timer;
  bool _isLoading = true;
  UserModel? _otherUserProfile;
  List<dynamic> _otherUserPackages = [];

  @override
  void initState() {
    super.initState();
    print('=== ChatScreen Init ===');
    print('otherUserId: ${widget.otherUserId}');
    print('otherUserName: ${widget.otherUserName}');
    print('myRole: ${widget.myRole}');
    print('======================');
    _loadMessages();
    _loadOtherUserProfile();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _loadMessages(refresh: true);
    });
  }

  Future<void> _loadOtherUserProfile() async {
    if (widget.otherUserId == null) {
      debugPrint('ChatScreen: Cannot load profile - otherUserId is null');
      return;
    }
    
    final otherRole = widget.myRole == UserRole.sponsor ? UserRole.creator : UserRole.sponsor;
    debugPrint('ChatScreen: Loading profile for user ${widget.otherUserId} with role ${otherRole == UserRole.creator ? "creator" : "sponsor"}');
    
    final result = await ApiService.getProfile(
      userId: widget.otherUserId!,
      role: otherRole,
    );
    
    if (!mounted) return;
    
    if (result['status'] == true) {
      setState(() {
        _otherUserProfile = UserModel.fromJson(result['data']);
      });
      debugPrint('ChatScreen: Profile loaded successfully');
      
      if (otherRole == UserRole.creator) {
        _loadOtherUserPackages();
      }
    } else {
      debugPrint('ChatScreen: Failed to load profile - ${result['message'] ?? "Unknown error"}');
    }
  }

  Future<void> _loadOtherUserPackages() async {
    if (widget.otherUserId == null) return;
    
    final result = await ApiService.getPackages(widget.otherUserId!);
    if (mounted && result['status'] == true) {
      setState(() {
        _otherUserPackages = result['data'] ?? [];
      });
    }
  }

  Future<void> _viewOtherUserProfile() async {
    // If profile is not loaded yet but we have otherUserId, try to load it
    if (_otherUserProfile == null && widget.otherUserId != null) {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        await _loadOtherUserProfile();
        
        // If profile is a creator, wait for packages to load
        if (_otherUserProfile != null && _otherUserProfile!.role == UserRole.creator) {
          await _loadOtherUserPackages();
        }
      } finally {
        if (mounted) {
          Navigator.of(context).pop(); // Close loading dialog
        }
      }

      // If still null after loading attempt, show error
      if (_otherUserProfile == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load profile. Please try again.'),
          ),
        );
        return;
      }
    }

    // If profile is still null and no otherUserId, show error
    if (_otherUserProfile == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile unavailable'),
          ),
        );
      }
      return;
    }

    // Show profile
    if (mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => ProfileQuickView(
          user: _otherUserProfile!,
          packages: _otherUserProfile!.role == UserRole.creator ? _otherUserPackages : null,
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool refresh = false}) async {
    final result = await ApiService.getMessages(widget.chatId);
    if (!mounted) return;

    if (result['status'] == true) {
      setState(() {
        _messages = result['data'];
        _isLoading = false;
      });
      // Scroll to bottom on first load
      if (!refresh) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_msgController.text.trim().isEmpty) return;

    final msg = _msgController.text.trim();
    _msgController.clear();

    // Optimistic update
    final tempMsg = {
      'message': msg,
      'sender_type': widget.myRole == UserRole.sponsor ? 'sponsor' : 'creator',
      'sender_id': widget.myId,
      'created_at': DateTime.now().toIso8601String(), // Temporary timestamp
    };

    setState(() {
      _messages.add(tempMsg);
    });
    _scrollToBottom();

    await ApiService.sendMessage(
      chatId: widget.chatId,
      senderRole: widget.myRole,
      senderId: widget.myId,
      message: msg,
    );
    
    // Refresh to get server timestamp and ensure sync
    _loadMessages(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final otherRole = widget.myRole == UserRole.sponsor ? UserRole.creator : UserRole.sponsor;
    final isCreatorProfile = otherRole == UserRole.creator;
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        title: InkWell(
          onTap: _viewOtherUserProfile,
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isCreatorProfile ? AppColors.tealStart : AppColors.coralRed,
                backgroundImage: widget.otherUserImage != null
                    ? NetworkImage('https://dormederes.com/connectcreator/${widget.otherUserImage}')
                    : null,
                child: widget.otherUserImage == null
                    ? Icon(
                        isCreatorProfile ? Icons.person : Icons.business,
                        size: 18,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherUserName,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_otherUserProfile != null)
                      Text(
                        isCreatorProfile
                            ? '@${_otherUserProfile!.tiktokUsername ?? "creator"}'
                            : _otherUserProfile!.companyName ?? 'Sponsor',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _viewOtherUserProfile,
            tooltip: 'View Profile',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isMe = (msg['sender_type'] == 'sponsor' && widget.myRole == UserRole.sponsor) ||
                                   (msg['sender_type'] == 'creator' && widget.myRole == UserRole.creator);
                      
                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: isMe ? AppColors.tealStart : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isMe ? 16 : 0),
                              bottomRight: Radius.circular(isMe ? 0 : 16),
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4, offset: const Offset(0, 2))
                            ],
                          ),
                          child: Text(
                            msg['message'],
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16), // Increased padding
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black12)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton(
                    mini: true,
                    onPressed: _sendMessage,
                    backgroundColor: AppColors.tealStart,
                    child: const Icon(Icons.send, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
