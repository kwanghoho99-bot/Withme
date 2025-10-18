// lib/services/swipe_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart';
import 'package:withme_project/screens/filter_screen.dart'; // ⭐️ FilterScreen import

// 프로필 데이터를 위한 기본 모델 (필요에 따라 필드 추가)
class ProfileData {
  final String id;
  final String nickname;
  final int age;
  final String city;
  final String bio;
  final String meetingPurpose;
  ProfileData({
    required this.id,
    required this.nickname,
    required this.age,
    required this.city,
    required this.bio,
    required this.meetingPurpose,
  });

  factory ProfileData.fromMap(Map<String, dynamic> map) {
    // ⭐️ [핵심 수정] DB 값이 null인 경우 안전하게 빈 문자열('') 또는 기본값으로 대체
    return ProfileData(
      id: map['user_id'] as String,
      nickname: (map['nickname'] as String?) ?? '이름 없음', // null이면 '이름 없음'
      age: map['age'] as int,
      city: (map['city'] as String?) ?? '도시 정보 없음', // null이면 기본값
      bio: (map['bio'] as String?) ?? '자기소개 없음', // null이면 기본값
      meetingPurpose: (map['meeting_purpose'] as String?) ?? '미정', // null이면 '미정'
    );
  }
}

class SwipeService {
  final _currentUserId = supabase.auth.currentUser!.id;

  // 스와이프 가능한 프로필 목록을 가져오는 함수
  Future<List<ProfileData>> fetchSwipeableProfiles(FilterData filter) async {
    try {
      // 1. 내가 이미 스와이프한 사용자 ID 목록을 가져옵니다.
      final List<Map<String, dynamic>> existingSwipes = await supabase
          .from('swipes')
          .select('swiped_id') // ⭐️ [수정] swiped_id -> swipee_id
          .eq('swiper_id', _currentUserId);

      final List<String> swipedIds = existingSwipes
          .map<String>((swipe) => swipe['swiped_id'] as String) // ⭐️ [수정] swiped_id -> swipee_id
          .toList();

      // 스와이프 목록에서 현재 사용자 ID를 제외하고, 이미 스와이프한 사용자 ID를 제외합니다.
      final excludeIds = [...swipedIds, _currentUserId];

      // 2. 필터 조건에 맞는 프로필을 쿼리합니다.
      var query = supabase
          .from('profiles')
          .select('*')
          .neq('user_id', _currentUserId) // 자기 자신 제외
          .gte('age', filter.minAge)      // 최소 나이 필터
          .lte('age', filter.maxAge);      // 최대 나이 필터

      // 3. 성별 필터 적용
      if (filter.gender != 'all') {
        query = query.eq('gender', filter.gender);
      }

      // 4. 이미 스와이프한 사용자 ID를 제외합니다.
      if (excludeIds.isNotEmpty) {
        query = query.not('user_id', 'in', '(${excludeIds.map((id) => '"$id"').join(',')})');
      }

      // 5. 데이터를 가져옵니다.
      final List<Map<String, dynamic>> data = await query.limit(20);

      return data.map(ProfileData.fromMap).toList();
    } catch (e) {
      // 디버깅을 위해 콘솔에 오류 출력
      print('프로필 로딩 오류: $e');
      // 오류가 발생하면 빈 리스트를 반환하여 앱이 멈추지 않게 합니다.
      return [];
    }
  }

  // 스와이프 기록 및 매칭 확인 함수
  Future<bool> recordSwipe(String swipedId, bool isLike) async {
    // 1. 좋아요/싫어요 기록
    await supabase.from('swipes').insert({
      'swiper_id': _currentUserId,
      'swiped_id': swipedId, // ⭐️ [수정] swiped_id -> swipee_id
      'is_like': isLike,
      // 'swipe_type'과 'swipe_time'은 DB에서 기본값으로 처리되거나 추가 정의 필요
    });

    // 좋아요가 아니면 매칭 확인할 필요 없음
    if (!isLike) {
      return false;
    }

    // 2. [핵심 매칭 로직] 상대방이 나를 이미 좋아요 했는지 확인
    final List<Map<String, dynamic>> counterSwipe = await supabase
        .from('swipes')
        .select('id')
        .eq('swiper_id', swipedId)   // 상대방이
        .eq('swiped_id', _currentUserId) // ⭐️ [수정] swiped_id -> swipee_id (나에게)
        .eq('is_like', true);        // 좋아요 했는지

    if (counterSwipe.isNotEmpty) {
      // 3. 매칭 성사! matches 테이블에 기록
      final userIds = [_currentUserId, swipedId];
      userIds.sort(); // user1_id < user2_id 규칙을 위해 정렬

      await supabase.from('matches').insert({
        'user1_id': userIds[0],
        'user2_id': userIds[1],
        'is_active': true,
      });

      // 4. chats 테이블에 채팅방 생성
      // user1_id < user2_id 규칙을 따르기 위해 정렬된 ID 사용
      await supabase.from('chats').insert({
        'user1_id': userIds[0],
        'user2_id': userIds[1],
      });

      return true; // 매칭 성공
    }

    return false; // 매칭 실패
  }
}