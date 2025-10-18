// lib/screens/messages_screen.dart 파일 생성

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart';

// 채팅방 목록에 표시될 데이터 모델
class ChatRoom {
  final int id;
  final String otherUserId;
  final String otherUserNickname;
  final String lastMessageTime;

  ChatRoom({
    required this.id,
    required this.otherUserId,
    required this.otherUserNickname,
    required this.lastMessageTime,
  });
}

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _currentUserId = supabase.auth.currentUser!.id;
  late final Future<List<ChatRoom>> _chatRoomsFuture;

  @override
  void initState() {
    super.initState();
    _chatRoomsFuture = _fetchChatRooms();
    // ⭐️ [다음 단계] Realtime 리스너를 설정하여 새 메시지가 올 때 목록을 갱신해야 합니다.
  }

  // 채팅방 목록 가져오기
  Future<List<ChatRoom>> _fetchChatRooms() async {
    // ⭐️ chats 테이블과 profiles 테이블을 JOIN하여 상대방 정보를 가져옵니다.
    // user1 또는 user2에 현재 사용자의 ID가 포함된 채팅방을 가져옵니다.
    final List<Map<String, dynamic>> data = await supabase
        .from('chats') // chats >> chats_with_profiles
    // 상대방의 profiles 정보를 같이 가져오기 위해 JOIN 쿼리 사용
        .select('*')
        .or('user1_id.eq.$_currentUserId,user2_id.eq.$_currentUserId')
        .order('last_message_at', ascending: false);
    return data.map((chat) {
      final user1Id = chat['user1_id'] as String;
      final user2Id = chat['user2_id'] as String;

      // 상대방 ID와 닉네임을 식별합니다.
      final isCurrentUser1 = user1Id == _currentUserId;
      final otherUserId = isCurrentUser1 ? user2Id : user1Id;

      // JOIN된 결과를 통해 상대방 닉네임을 가져옵니다.
      final otherUserNickname = isCurrentUser1
          ? (chat['user2'] as Map<String, dynamic>)['nickname']
          : (chat['user1'] as Map<String, dynamic>)['nickname'];

      return ChatRoom(
        id: chat['id'] as int,
        otherUserId: otherUserId,
        otherUserNickname: otherUserNickname as String,
        lastMessageTime: chat['last_message_at'].toString().substring(0, 16),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ChatRoom>>(
      future: _chatRoomsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('채팅 목록 로딩 오류: ${snapshot.error}'));
        }

        final chatRooms = snapshot.data ?? [];
        if (chatRooms.isEmpty) {
          return const Center(
            child: Text('매칭된 상대가 없습니다. 스와이프를 시작하세요! 👆'),
          );
        }

        // 채팅방 목록 UI
        return ListView.builder(
          itemCount: chatRooms.length,
          itemBuilder: (context, index) {
            final room = chatRooms[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(room.otherUserNickname, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('마지막 활동: ${room.lastMessageTime}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // ⭐️ [다음 단계] ChatScreen으로 이동하며 chat_id를 전달해야 함
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${room.otherUserNickname}과의 채팅방으로 이동 예정 (ID: ${room.id})')),
                );
              },
            );
          },
        );
      },
    );
  }
}