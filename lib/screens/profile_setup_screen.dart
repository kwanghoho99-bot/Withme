// lib/screens/profile_setup_screen.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/profile_service.dart'; // ⭐️ [필수] 서비스 파일 임포트

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nicknameController = TextEditingController();
  final _bioController = TextEditingController();
  final supabase = Supabase.instance.client;

  // 임시 상태 변수 (대표님의 기존 로직에 맞춤)
  String? _selectedGender;
  String? _selectedPurpose;
  int? age; // 나이는 int 타입으로 가정

  bool _isLoading = false;

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // ⭐️ [수정] 프로필 저장 로직 (createProfile 함수 사용)
  Future<void> _saveProfile() async {
    if (_isLoading) return;

    // 필수 필드 검증 (나이와 성별, 목적은 필수라고 가정)
    if (_nicknameController.text.trim().isEmpty ||
        age == null ||
        _selectedGender == null ||
        _selectedPurpose == null) {
      _showSnackBar('모든 필수 정보를 입력해주세요.');
      return;
    }

    final userId = supabase.auth.currentUser!.id;

    setState(() => _isLoading = true);

    try {
      // ProfileData 객체 생성
      final newProfile = ProfileData(
        userId: userId,
        nickname: _nicknameController.text.trim(),
        age: age!,
        gender: _selectedGender!,
        city: '미정', // 초기 설정 시 City 정보가 없다면 기본값 사용
        bio: _bioController.text.trim(),
        meetingPurpose: _selectedPurpose!,
      );

      // ⭐️ [핵심 수정] createProfile 함수를 직접 호출
      await createProfile(newProfile);

      _showSnackBar('프로필 설정 완료! 메인 화면으로 이동합니다.');

      // TODO: 성공 후 메인 화면으로 이동 로직 추가 (예: Navigator.pushReplacement)

    } catch (e) {
      _showSnackBar('프로필 저장 실패: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ⭐️ [임시] 단순 레이아웃으로 변경 (대표님의 원래 UI에 맞게 다시 구성 필요)
    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필 설정', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFF8C8DC),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 닉네임 입력 필드
            _buildTextField('닉네임', _nicknameController, TextInputType.text),

            // 나이 입력 (임시 Dropdown 또는 Text Field로 대체)
            _buildAgeInput(),

            // 성별 선택 (임시 Dropdown)
            _buildGenderDropdown(),

            // 만남 목적 선택 (임시 Dropdown)
            _buildPurposeDropdown(),

            // 자기소개 입력 필드
            _buildTextField('자기소개', _bioController, TextInputType.multiline, maxLines: 5),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: _isLoading ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF8C8DC),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Text('프로필 시작하기', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // ⭐️ [임시 위젯] UI 구성을 위한 더미 함수
  Widget _buildTextField(String label, TextEditingController controller, TextInputType inputType, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: '성별',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        ),
        value: _selectedGender,
        hint: const Text('성별을 선택하세요'),
        items: const ['남자', '여자', '기타']
            .map((label) => DropdownMenuItem(
          value: label,
          child: Text(label),
        ))
            .toList(),
        onChanged: (value) {
          setState(() {
            _selectedGender = value;
          });
        },
      ),
    );
  }

  Widget _buildPurposeDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: '만남 목적',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        ),
        value: _selectedPurpose,
        hint: const Text('만남 목적을 선택하세요'),
        items: const ['데이트', '친구', '스터디']
            .map((label) => DropdownMenuItem(
          value: label,
          child: Text(label),
        ))
            .toList(),
        onChanged: (value) {
          setState(() {
            _selectedPurpose = value;
          });
        },
      ),
    );
  }

  Widget _buildAgeInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: TextFormField(
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: '나이',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        ),
        onChanged: (value) {
          age = int.tryParse(value);
        },
      ),
    );
  }
}