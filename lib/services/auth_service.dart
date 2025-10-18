// lib/services/auth_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart'; // supabase 인스턴스 사용

class AuthService {
  // 1. 회원가입
  Future<void> signUp(String email, String password) async {
    try {
      await supabase.auth.signUp(
        email: email,
        password: password,
      );
    } on AuthException {
      rethrow; // Auth 관련 예외는 호출자(UI)가 처리하도록 던져줍니다.
    } catch (e) {
      // 그 외 일반 예외 처리
      throw Exception('회원가입 중 예상치 못한 오류 발생');
    }
  }

  // 2. 로그인
  Future<void> signIn(String email, String password) async {
    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw Exception('로그인 중 예상치 못한 오류 발생');
    }
  }

  // 3. 로그아웃
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // 4. 프로필 존재 여부 확인 (인증 상태 리스너가 사용)
  Future<bool> checkProfileExists(String userId) async {
    final response = await supabase
        .from('profiles')
        .select('user_id')
        .eq('user_id', userId)
        .limit(1)
        .maybeSingle();

    return response != null && response.isNotEmpty;
  }
}

// UI에서 사용할 인스턴스
final authService = AuthService();