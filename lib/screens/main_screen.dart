// lib/screens/main_screen.dart (전체 교체)

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:withme_project/utils/constants.dart';
import 'swipe_screen.dart';
import 'messages_screen.dart';
import 'mypage_screen.dart';
import 'filter_screen.dart'; // ⭐️ FilterScreen import
import 'package:supabase_flutter/supabase_flutter.dart' hide Supabase;
import 'package:withme_project/screens/my_profile_screen.dart';
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // ⭐️ [핵심] 필터 상태를 MainScreen에서 관리
  FilterData _currentFilter = FilterData();

  // 하단 네비게이션에 연결할 화면 목록 (FilterData를 전달하도록 변경)
  late final List<Widget> _widgetOptions = <Widget>[
    SwipeScreen(currentFilter: _currentFilter), // ⭐️ 필터 데이터 전달
    const MessagesScreen(),
    const MyProfileScreen(),
  ];

  // ⭐️ 필터 화면을 띄우고 결과를 받는 함수
  void _openFilterScreen() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FilterScreen(currentFilter: _currentFilter),
      ),
    );

    // 필터 설정이 변경되고 돌아왔다면
    if (result is FilterData) {
      setState(() {
        _currentFilter = result;
        // SwipeScreen을 새로운 필터 데이터로 다시 생성하여 업데이트
        _widgetOptions[0] = SwipeScreen(currentFilter: _currentFilter);
      });
      // ⭐️ SwipeScreen이 새 필터로 리로드되도록 _selectedIndex를 강제 갱신할 필요는 없음 (StatefulWidget의 생성자 변경으로 충분)
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  // 마이페이지로 이동하는 함수
  void _goToMyProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MyProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Withme'),
        actions: [
          // ⭐️ [추가] 매칭 탭에서만 필터 버튼 표시
          if (_selectedIndex == 0)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _openFilterScreen,
            ),

          // 임시 디버깅용 유저 ID 표시 (나중에 제거)
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Text(
                user?.id.substring(0, 4) ?? 'N/A',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),

      body: _widgetOptions.elementAt(_selectedIndex),

      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.flash_on),
            label: '매칭',
          ),
          // ... (나머지 BottomNavigationBarItem 유지)
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: '메시지',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '마이페이지',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey, // 선택되지 않은 아이콘 색상 추가
        onTap: _onItemTapped,
      ),
    );
  }
}