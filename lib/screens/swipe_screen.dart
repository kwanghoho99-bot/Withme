import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/services/swipe_service.dart';
import 'package:withme_project/utils/constants.dart';
import 'filter_screen.dart';

// 이 위젯은 FilterData를 인자로 받습니다.
class SwipeScreen extends StatefulWidget {
  final FilterData currentFilter;

  const SwipeScreen({super.key, required this.currentFilter});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  final SwipeService swipeService = SwipeService();

  List<ProfileData> _profiles = [];
  bool _isLoading = true;
  late RealtimeChannel _matchesChannel;

  // ⭐️ 로컬 이미지 경로를 상수로 명시적으로 정의
  static const String _localImagePath = 'assets/images/ssg1.jpg';

  @override
  void initState() {
    super.initState();
    _fetchProfiles();
    _setupRealtimeMatchListener();
  }

  // 매칭된 프로필을 가져오는 초기 로딩 함수 (기존 Supabase 로직)
  Future<void> _fetchProfiles() async {
    setState(() { _isLoading = true; });
    try {
      final profiles = await swipeService.fetchSwipeableProfiles(widget.currentFilter);
      setState(() {
        _profiles = profiles;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('프로필 로딩 오류: $e')),
        );
      }
      setState(() { _isLoading = false; });
    }
  }

  // 실시간 매칭 알림 리스너 설정 (기존 Supabase 로직)
  void _setupRealtimeMatchListener() {
    final currentUserId = supabase.auth.currentUser!.id;

    _matchesChannel = supabase.channel('matches_update');

    _matchesChannel.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'matches',
      callback: (PostgresChangePayload payload) {
        final newRow = payload.newRecord;
        if (newRow == null) return;

        final user1Id = newRow['user1_id'] as String?;
        final user2Id = newRow['user2_id'] as String?;
        if (newRow['user1_id'] != currentUserId && newRow['user2_id'] != currentUserId) {
          return;
        }
        if (user1Id == currentUserId || user2Id == currentUserId) {
          if (mounted) _showMatchSuccessSnackbar();
        }
      },
    );

    _matchesChannel.subscribe((status, [err]) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        debugPrint('✅ Realtime subscribed');
      } else if (status == RealtimeSubscribeStatus.channelError) {
        debugPrint('⚠️ Channel error: $err');
      } else if (status == RealtimeSubscribeStatus.closed) {
        debugPrint('ℹ️ Channel closed');
      }
    });
  }

  @override
  void dispose() {
    _matchesChannel.unsubscribe();
    supabase.removeChannel(_matchesChannel);
    super.dispose();
  }

  // 스와이프 처리 함수 (기존 Supabase 로직)
  Future<void> _handleSwipe(ProfileData profile, bool isLike) async {
    final isMatch = await swipeService.recordSwipe(profile.id, isLike);

    if (isMatch) { /* 매칭 알림은 리스너가 처리 */ }

    _profiles.remove(profile);

    if (_profiles.length < 5) {
      await _loadMoreProfiles();
    }

    setState(() {});
  }

  // 추가 프로필 로드 (기존 Supabase 로직)
  Future<void> _loadMoreProfiles() async {
    _profiles.addAll(await swipeService.fetchSwipeableProfiles(widget.currentFilter));
  }

  // 매칭 성공 알림 표시 (기존 로직)
  void _showMatchSuccessSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 매칭 성공! 이제 메시지를 보낼 수 있습니다.'),
        duration: Duration(seconds: 3),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ⭐️ 프로필 카드 UI 빌더 (이미지 로딩 부분만 수정)
  Widget _buildProfileCard(ProfileData profile) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias, // 이미지가 카드의 경계를 따르도록 설정
      child: Stack(
        children: [
          // ⭐️ 로컬 애셋 'ssg.jpg'를 하드코딩하여 배경 이미지로 표시
          // Image.asset을 Stack의 배경으로 확장시킵니다.
          Positioned.fill( // Stack 내부에서 위젯이 부모 위젯 크기 전체를 채우도록 설정
            child: Image.asset(
              _localImagePath, // ⭐️ 로컬 이미지 경로 상수 사용
              fit: BoxFit.cover,
              // 로컬 파일 로드 실패 시 아이콘을 표시
              errorBuilder: (context, error, stackTrace) {
                // 이 에러 빌더는 애셋 등록이 제대로 되어있다면 실행되지 않아야 합니다.
                return Container(
                  color: Colors.blueGrey.shade100,
                  alignment: Alignment.center,
                  child: const Icon(Icons.person, size: 100, color: Colors.grey),
                );
              },
            ),
          ),

          // 정보 오버레이 (기존 로직 유지)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${profile.nickname}, ${profile.age}',
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '만남 목적: ${profile.meetingPurpose}',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    profile.bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // build 함수 (기존 로직 유지)
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_profiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('더 이상 스와이프할 상대가 없습니다 😭', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => FilterScreen(currentFilter: widget.currentFilter),
                  ),
                ).then((_) => _fetchProfiles());
              },
              icon: const Icon(Icons.filter_list),
              label: const Text('필터 변경'),
            ),
          ],
        ),
      );
    }

    final currentProfile = _profiles.first;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Expanded(
            child: Dismissible(
              key: ValueKey(currentProfile.id),
              direction: DismissDirection.horizontal,
              onDismissed: (direction) {
                final isLike = direction == DismissDirection.startToEnd;
                _handleSwipe(currentProfile, isLike);
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 20),
                child: const Icon(Icons.close, color: Colors.white, size: 40),
              ),
              secondaryBackground: Container(
                color: Colors.green,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.favorite, color: Colors.white, size: 40),
              ),
              child: _buildProfileCard(currentProfile),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FloatingActionButton(
                heroTag: 'dislike',
                onPressed: () => _handleSwipe(currentProfile, false),
                backgroundColor: Colors.redAccent,
                child: const Icon(Icons.close, color: Colors.white),
              ),
              FloatingActionButton(
                heroTag: 'like',
                onPressed: () => _handleSwipe(currentProfile, true),
                backgroundColor: Colors.green,
                child: const Icon(Icons.favorite, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}