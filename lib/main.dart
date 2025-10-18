// lib/main.dart (최종 버전)
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart';
import 'package:withme_project/screens/auth_screen.dart';
import 'package:withme_project/screens/profile_setup_screen.dart';
import 'package:withme_project/screens/main_screen.dart';
import 'package:withme_project/screens/profile_screen.dart';
import 'package:withme_project/screens/swipe_screen.dart'; // ⭐️ 이 파일 임포트

import 'package:withme_project/services/auth_service.dart';
import 'package:withme_project/services/profile_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await Firebase.initializeApp();

  // Supabase 초기화 (constants.dart의 키 사용)
  await Supabase.initialize(
    url: SUPABASE_URL,
    anonKey: SUPABASE_ANON_KEY,
  );

  runApp(const AuthApp());
}
// FCM 토큰을 업데이트하는 함수
Future<void> updateFCMToken(String token) async {
  final userId = supabase.auth.currentUser!.id;

  await supabase
      .from('profiles')
      .update({
    'fcm_token': token,
    'updated_at': DateTime.now().toIso8601String(),
  })
      .eq('user_id', userId);
}
Future<void> initializeFCM() async {
  // 1. Firebase Messaging 인스턴스 초기화
  final fcm = FirebaseMessaging.instance;

  // 2. 권한 요청 (iOS/Web 필수)
  await fcm.requestPermission();




  // 3. FCM 토큰 가져오기
  final token = await fcm.getToken();

  if (kDebugMode) {
    print('==================================================');
    print('FCM Token Result: $token'); // ⭐️ 토큰이 null인지, 문자열인지 확인
    print('==================================================');
  }

  if (token != null) {
    if (kDebugMode) {
      print('FCM Token: $token');
    }

    // 4. DB에 토큰 저장
    try {
      await updateFCMToken(token);
    } catch (e) {
      if (kDebugMode) {
        print('FCM 토큰 DB 저장 실패: $e');
      }
    }
  }

  // 5. 메시지 수신 핸들러 설정 (추후 자세히 구현)
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    // 앱이 포그라운드일 때 알림 수신
    if (kDebugMode) {
      print('Got a message whilst in the foreground!');
    }
  });
}

// ====================================================
// 1. 앱의 기본 구조
// ====================================================
class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Withme App',
      theme: ThemeData(
        primaryColor: const Color(0xFFF8C8DC), // 핑크
        scaffoldBackgroundColor: Colors.white, // 흰색 배경
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(
            0xFFF8C8DC, // Primary Color의 16진수 값
            <int, Color>{
              50: Color(0xFFFEF8FB),
              100: Color(0xFFFDEEF5),
              200: Color(0xFFFCDDE9),
              300: Color(0xFFF9C8DC), // 주요 색상
              400: Color(0xFFF7B9D4),
              500: Color(0xFFF5A9CC),
              600: Color(0xFFF39FC4),
              700: Color(0xFFF093BA),
              800: Color(0xFFEE86B0),
              900: Color(0xFFEB6CA1),
            },
          ),
        ).copyWith(
          // Secondary Color는 흰색이나 약간의 회색으로 설정하여 대비를 유지합니다.
          secondary: const Color(0xFFF8C8DC),
        ),
      ),
      // 앱의 시작점: 인증 상태를 리스닝합니다.
      home: const AuthStateListener()
      //home: const SwipeScreen(),
    );
  }
}

class AuthStateListener extends StatelessWidget {
  const AuthStateListener({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 세션이 없으면 로그인/회원가입 화면
        if (!snapshot.hasData || snapshot.data!.session == null) {
          return const AuthScreen();
        }

        // 인증이 되었다면 프로필 확인
        final userId = snapshot.data!.session!.user.id;
        return FutureBuilder<bool>(
          future: authService.checkProfileExists(userId),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (profileSnapshot.hasData && profileSnapshot.data!) {
              // 프로필이 있으면 메인 화면으로 이동
              return const MainScreen();
            } else {
              // 프로필이 없으면 프로필 설정 화면으로 이동
              return const ProfileSetupScreen();
            }
          },
        );
      },
    );
  }
}