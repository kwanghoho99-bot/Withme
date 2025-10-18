// lib/screens/filter_screen.dart

import 'package:flutter/material.dart';

// 필터 상태를 저장할 간단한 모델 (나중에 상태 관리 패턴으로 확장 가능)
class FilterData {
  int minAge;
  int maxAge;
  String meetingPurpose; // 현재 선택된 만남 목적
  final String gender; // 'male', 'female', 'all'
  FilterData({
    this.minAge = 20,
    this.maxAge = 40,
    this.meetingPurpose = '모두', // '모두'는 필터링하지 않음을 의미
    this.gender = 'all',
  });
}

class FilterScreen extends StatefulWidget {
  final FilterData currentFilter; // 현재 설정된 필터 값을 받음

  const FilterScreen({super.key, required this.currentFilter});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late FilterData _filterData;

  final List<String> _purposeOptions = [
    '모두',
    '진지한 인연',
    '가벼운 만남',
    '취미/친구',
  ];

  @override
  void initState() {
    super.initState();
    // 전달받은 필터 값을 복사하여 내부 상태로 사용
    _filterData = FilterData(
      minAge: widget.currentFilter.minAge,
      maxAge: widget.currentFilter.maxAge,
      meetingPurpose: widget.currentFilter.meetingPurpose,
    );
  }

  void _applyFilter() {
    // ⭐️ [핵심] 필터 적용 버튼 클릭 시, 변경된 필터 데이터를 반환
    Navigator.of(context).pop(_filterData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DIY 필터 설정'),
        actions: [
          TextButton(
            onPressed: _applyFilter,
            child: const Text('적용', style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 나이 범위 필터
            const Text('나이 범위', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${_filterData.minAge}세 - ${_filterData.maxAge}세'),
            RangeSlider(
              values: RangeValues(_filterData.minAge.toDouble(), _filterData.maxAge.toDouble()),
              min: 18,
              max: 60,
              divisions: 42,
              labels: RangeLabels(
                _filterData.minAge.toString(),
                _filterData.maxAge.toString(),
              ),
              onChanged: (RangeValues values) {
                setState(() {
                  _filterData.minAge = values.start.round();
                  _filterData.maxAge = values.end.round();
                });
              },
            ),
            const Divider(height: 40),

            // 2. 만남 목적 필터 (Zone)
            const Text('만남 목적 (Zone)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8.0,
              children: _purposeOptions.map((purpose) {
                return ChoiceChip(
                  label: Text(purpose),
                  selected: _filterData.meetingPurpose == purpose,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _filterData.meetingPurpose = purpose;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const Divider(height: 40),

            // 3. ⭐️ 프리미엄 전용 필터 슬롯 (수익화 모델 예시)
            const Text('프리미엄 필터: 유저 코드 (#AB) 등', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '프리미엄 구독 시, N가지 조건을 무제한 조합하여 초정밀 검색이 가능합니다.',
                style: TextStyle(color: Colors.purple, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}