// lib/screens/my_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:withme_project/services/profile_service.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  late Future<ProfileData> _profileFuture;
  final _nicknameController = TextEditingController();
  final _ageController = TextEditingController();
  final _cityController = TextEditingController();
  final _bioController = TextEditingController();
  final _purposeController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = getMyProfile(); // 초기 데이터 로딩
  }

  // 데이터 로딩이 완료되면 컨트롤러에 값 설정
  void _setControllers(ProfileData profile) {
    _nicknameController.text = profile.nickname;
    _ageController.text = profile.age.toString();
    _cityController.text = profile.city;
    _bioController.text = profile.bio;
    _purposeController.text = profile.meetingPurpose;
  }

  // 프로필 수정 로직
  Future<void> _updateProfile(ProfileData currentProfile) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 수정된 데이터로 ProfileData 객체 생성
      final updatedProfile = ProfileData(
        userId: currentProfile.userId,
        nickname: _nicknameController.text,
        age: int.tryParse(_ageController.text) ?? currentProfile.age,
        gender: currentProfile.gender,
        city: _cityController.text,
        bio: _bioController.text,
        meetingPurpose: _purposeController.text,
      );

      await updateMyProfile(updatedProfile);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('프로필이 성공적으로 수정되었습니다.')),
        );
      }
      // 성공 후 Future를 다시 로딩하여 화면 갱신
      setState(() {
        _profileFuture = getMyProfile();
        _isLoading = false;
      });

    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('프로필 수정 실패: $error')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('내 프로필 수정'),
        backgroundColor: const Color(0xFFF8C8DC), // 은은한 핑크 테마 적용
      ),
      body: FutureBuilder<ProfileData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('데이터 로딩 오류: ${snapshot.error}'));
          }

          final profile = snapshot.data!;
          // 컨트롤러에 초기 데이터 설정 (최초 1회만 호출)
          if (_nicknameController.text.isEmpty) {
            _setControllers(profile);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField('닉네임', _nicknameController, TextInputType.text),
                _buildTextField('나이', _ageController, TextInputType.number),
                _buildTextField('사는 곳', _cityController, TextInputType.text),
                _buildTextField('만남 목적', _purposeController, TextInputType.text),
                _buildTextField('자기소개', _bioController, TextInputType.multiline, maxLines: 5),

                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _isLoading ? null : () => _updateProfile(profile),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF8C8DC),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : const Text('프로필 저장', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 텍스트 필드 빌더 함수
  Widget _buildTextField(String label, TextEditingController controller, TextInputType inputType, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(color: Color(0xFFF8C8DC)),
          ),
        ),
      ),
    );
  }
}