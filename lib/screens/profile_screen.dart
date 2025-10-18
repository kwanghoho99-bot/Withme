import 'package:flutter/material.dart';

// Firebase 관련 패키지를 모두 제거하여 초기화 오류를 회피합니다.
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ⭐️ 로컬 애셋 경로. 실제 파일명과 일치하는지 확인해주세요.
  // 예시: 'assets/images/my_profile.jpg'
  final String localAssetPath = 'assets/images/ssg1.jpg';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필 설정 (로컬 이미지)'),
        backgroundColor: Colors.indigo.shade500,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: 50),
              // 로컬 이미지를 표시하는 위젯
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  // 이미지를 원형으로 표시
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    // AssetImage을 사용하여 로컬 이미지 로드
                    image: AssetImage(localAssetPath),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                '로컬 애셋이 성공적으로 로드되었습니다. 누군가에게 보여주기 좋습니다!',
                style: TextStyle(fontSize: 16, color: Colors.indigo.shade700),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
