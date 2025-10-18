import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

// Firebase Storage와 프로필 데이터 저장을 처리하는 서비스
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Firestore/Supabase에서 현재 인증된 사용자 ID를 가져온다고 가정합니다.
  // 실제 구현 시 userId를 외부에서 주입받아야 합니다.
  final String userId;

  StorageService({required this.userId});

  // 1. 프로필 이미지를 Firebase Storage에 업로드
  Future<String?> uploadProfilePicture(File imageFile) async {
    try {
      // Storage에 저장될 경로: users/{userId}/profile_picture.jpg
      String filePath = 'users/$userId/profile_picture.jpg';

      // 업로드 태스크 시작
      UploadTask uploadTask = _storage.ref().child(filePath).putFile(imageFile);

      // 업로드가 완료될 때까지 기다림
      TaskSnapshot snapshot = await uploadTask;

      // 업로드된 이미지의 다운로드 URL 가져오기
      String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      print('Firebase Storage Error: ${e.message}');
      // 업로드 실패 시 null 반환
      return null;
    } catch (e) {
      print('General Upload Error: $e');
      return null;
    }
  }

  // 2. (선택적) 기존 프로필 이미지 URL을 가져오는 함수
  Future<String?> getProfilePictureUrl() async {
    try {
      String filePath = 'users/$userId/profile_picture.jpg';
      String downloadUrl = await _storage.ref().child(filePath).getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      // 파일이 없으면 에러가 발생하며, 이 경우 null을 반환합니다.
      return null;
    }
  }
}
