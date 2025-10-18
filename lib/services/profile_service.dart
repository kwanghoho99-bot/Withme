// lib/services/profile_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart';


// 1. 프로필 데이터 모델 (ProfileData) 정의
class ProfileData {
  final String userId;
  String nickname;
  int age;
  String gender; // ⭐️ [수정 완료] gender 필드 포함
  String city;
  String bio;
  String meetingPurpose;

  ProfileData({
    required this.userId,
    required this.nickname,
    required this.age,
    required this.gender,
    required this.city,
    required this.bio,
    required this.meetingPurpose,
  });

  factory ProfileData.fromMap(Map<String, dynamic> map) {
    // 널 안전성 강화: DB 값이 null이면 기본값으로 대체합니다.
    return ProfileData(
      userId: map['user_id'] as String,
      nickname: (map['nickname'] as String?) ?? '이름 없음',
      age: (map['age'] as int?) ?? 20,
      gender: (map['gender'] as String?) ?? '미공개', // ⭐️ gender 처리
      city: (map['city'] as String?) ?? '도시 정보 없음',
      bio: (map['bio'] as String?) ?? '자기소개 없음',
      meetingPurpose: (map['meeting_purpose'] as String?) ?? '미정',
    );
  }

  // 맵 형태로 변환 (DB 업데이트/생성 시 공통으로 사용)
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'nickname': nickname,
      'age': age,
      'gender': gender, // ⭐️ gender 포함
      'city': city,
      'bio': bio,
      'meeting_purpose': meetingPurpose,
    };
  }
}

// 2. 새로운 프로필 생성 함수 (초기 셋업 시 사용)
Future<void> createProfile(ProfileData profile) async {
  // DB의 profiles 테이블에 새 레코드를 insert합니다.
  await supabase.from('profiles').insert(profile.toMap());
}

// 3. 프로필 정보 조회 함수 (마이페이지/스와이프 시 사용)
Future<ProfileData> getMyProfile() async {
  final userId = supabase.auth.currentUser!.id;

  final response = await supabase
      .from('profiles')
      .select('*')
      .eq('user_id', userId)
      .single();

  return ProfileData.fromMap(response);
}

// 4. 프로필 정보 수정 함수 (마이페이지에서 수정 시 사용)
Future<void> updateMyProfile(ProfileData profile) async {
  final userId = supabase.auth.currentUser!.id;

  // 업데이트 시 'user_id'나 'gender'는 제외하고 변경 가능한 필드만 전달
  final updateMap = {
    'nickname': profile.nickname,
    'age': profile.age,
    // gender는 마이페이지에서 수정하지 않는 것이 일반적이므로 제외합니다.
    'city': profile.city,
    'bio': profile.bio,
    'meeting_purpose': profile.meetingPurpose,
    'updated_at': DateTime.now().toIso8601String(), // 업데이트 시간 기록
  };

  await supabase
      .from('profiles')
      .update(updateMap)
      .eq('user_id', userId);
}