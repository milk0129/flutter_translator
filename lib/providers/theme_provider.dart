import 'package:flutter/material.dart';

// 앱의 테마 상태를 관리하는 클래스
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // 기본값은 시스템 설정 따름

  // 외부에서 현재 테마 모드를 읽을 수 있도록 getter 제공
  ThemeMode get themeMode => _themeMode;

  // 테마 모드를 변경하는 함수
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners(); // 상태 변경을 구독자에게 알림
  }
}