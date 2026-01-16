import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../models/user_model.dart';
import '../../models/user_role.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../chat_screen.dart';

class CreatorChatScreen extends StatefulWidget {
  final UserModel user;
  const CreatorChatScreen({super.key, required this.user});

  @override
  State<CreatorChatScreen> createState() => _CreatorChatScreenState();
}

class _CreatorChatScreenState extends State<CreatorChatScreen> {
  List<dynamic> _chats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final result = await ApiService.getChats(userId: widget.user.id, role: UserRole.creator);
    if (!mounted) return;
    
    setState(() {
      _isLoading = false;
      if (result['status'] == true) {
        _chats = result['data'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
             icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
             onPressed: () {
               setState(() => _isLoading = true);
               _loadChats();
             },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.tealStart))
          : _chats.isEmpty
              ? const Center(child: Text('No messages yet. Start applying to campaigns!'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _chats.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final chat = _chats[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: chat['other_image'] != null
                            ? NetworkImage('https://dormederes.com/connectcreator/${chat['other_image']}')
                            : null,
                        child: chat['other_image'] == null
                            ? const Icon(Icons.business, color: Colors.grey)
                            : null,
                      ),
                      title: Text(
                        chat['other_name'] ?? 'Sponsor',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        chat['last_message'] ?? 'No messages yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      onTap: () async {
                        // Parse other_id - handle both field names and types
                        final otherIdRaw = chat['other_id'] ?? chat['other_user_id'];
                        final otherId = otherIdRaw is int ? otherIdRaw : int.tryParse(otherIdRaw?.toString() ?? '0') ?? 0;
                        
                        print('=== Opening Chat ===');
                        print('Chat data: $chat');
                        print('other_id raw: $otherIdRaw');
                        print('other_id parsed: $otherId');
                        print('===================');
                        
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: int.parse(chat['chat_id'].toString()),
                              otherUserName: chat['other_name'] ?? 'Sponsor',
                              myRole: UserRole.creator,
                              myId: widget.user.id,
                              otherUserId: otherId > 0 ? otherId : null,
                              otherUserImage: chat['other_image'],
                            ),
                          ),
                        );
                        _loadChats();
                      },
                    );
                  },
                ),
    );
  }
}
