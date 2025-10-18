// lib/services/profile_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart'; // supabase 인스턴스 사용


// 1. 프로필 데이터 모델 (ProfileData) 정의
class ProfileData {
  final String userId;
  String nickname;
  int age;
  String city;
  String bio;
  String meetingPurpose;

  ProfileData({
    required this.userId,
    required this.nickname,
    required this.age,
    required this.city,
    required this.bio,
    required this.meetingPurpose,
  });

  factory ProfileData.fromMap(Map<String, dynamic> map) {
    // ⭐️ 널 안전성 강화: DB 값이 null이면 기본값으로 대체합니다.
    return ProfileData(
      userId: map['user_id'] as String,
      nickname: (map['nickname'] as String?) ?? '이름 없음',
      age: (map['age'] as int?) ?? 20,
      city: (map['city'] as String?) ?? '도시 정보 없음',
      bio: (map['bio'] as String?) ?? '자기소개 없음',
      meetingPurpose: (map['meeting_purpose'] as String?) ?? '미정',
    );
  }

  // 맵 형태로 변환 (DB 업데이트 시 사용)
  Map<String, dynamic> toMap() {
    return {
      'nickname': nickname,
      'age': age,
      'city': city,
      'bio': bio,
      'meeting_purpose': meetingPurpose,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}

// 2. 프로필 정보 조회 함수
Future<ProfileData> getMyProfile() async {
  final userId = supabase.auth.currentUser!.id;

  // 현재 사용자의 user_id와 일치하는 프로필을 조회합니다.
  final response = await supabase
      .from('profiles')
      .select('*')
      .eq('user_id', userId)
      .single(); // 하나의 레코드만 가져옵니다.

  return ProfileData.fromMap(response);
}

// 3. 프로필 정보 수정 함수
Future<void> updateMyProfile(ProfileData profile) async {
  final userId = supabase.auth.currentUser!.id;

  // user_id와 일치하는 레코드를 찾아 업데이트합니다.
  await supabase
      .from('profiles')
      .update(profile.toMap())
      .eq('user_id', userId);
}
