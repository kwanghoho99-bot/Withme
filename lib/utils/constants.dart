// lib/utils/constants.dart
import 'package:supabase_flutter/supabase_flutter.dart';

// [중요!] 여기에 확보한 URL과 Key를 붙여넣으세요.
const String SUPABASE_URL = 'https://shfwfeisbykbzmvpixur.supabase.co';
const String SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNoZndmZWlzYnlrYnptdnBpeHVyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAxNjc0NzAsImV4cCI6MjA3NTc0MzQ3MH0.J3ge4Um28k1S-JPOLrto1B-ty8GlOzTeD7R-eanfjjA';

// Supabase 클라이언트 초기화 및 접속에 사용될 전역 인스턴스
final supabase = Supabase.instance.client;