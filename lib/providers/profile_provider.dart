import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DashboardWidget {
  profile('프로필', Icons.person_outline),
  myRecipes('나의 레시피', Icons.restaurant_menu),
  savedRecipes('저장한 레시피', Icons.favorite),
  recentRecipes('최근 본 레시피', Icons.history),
  myBasket('나의 장바구니', Icons.shopping_bag);

  final String label;
  final IconData icon;
  const DashboardWidget(this.label, this.icon);
}

class DashboardWidgetConfig {
  final DashboardWidget widget;
  final bool isVisible;
  final int order;

  DashboardWidgetConfig({
    required this.widget,
    required this.isVisible,
    required this.order,
  });

  DashboardWidgetConfig copyWith({
    DashboardWidget? widget,
    bool? isVisible,
    int? order,
  }) {
    return DashboardWidgetConfig(
      widget: widget ?? this.widget,
      isVisible: isVisible ?? this.isVisible,
      order: order ?? this.order,
    );
  }
}

class ProfileProvider with ChangeNotifier {
  String _nickname = '하무 셰프';
  String _statusMessage = '오늘도 요리해볼까요?';
  String? _profileImagePath;

  List<DashboardWidgetConfig> _widgetConfigs = [
    DashboardWidgetConfig(widget: DashboardWidget.profile, isVisible: true, order: 0),
    DashboardWidgetConfig(widget: DashboardWidget.myRecipes, isVisible: true, order: 1),
    DashboardWidgetConfig(widget: DashboardWidget.savedRecipes, isVisible: true, order: 2),
    DashboardWidgetConfig(widget: DashboardWidget.recentRecipes, isVisible: true, order: 3),
    DashboardWidgetConfig(widget: DashboardWidget.myBasket, isVisible: true, order: 4),
  ];

  // Getters
  String get nickname => _nickname;
  String get statusMessage => _statusMessage;
  String? get profileImagePath => _profileImagePath;
  List<DashboardWidgetConfig> get widgetConfigs => List.unmodifiable(_widgetConfigs);

  static const String _nicknameKey = 'profile_nickname';
  static const String _statusMessageKey = 'profile_status_message';
  static const String _profileImageKey = 'profile_image_path';
  static const String _widgetConfigsKey = 'dashboard_widget_configs';

  ProfileProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _nickname = prefs.getString(_nicknameKey) ?? '하무 셰프';
    _statusMessage = prefs.getString(_statusMessageKey) ?? '오늘도 요리해볼까요?';
    _profileImagePath = prefs.getString(_profileImageKey);

    // 위젯 설정 로드
    final configsJson = prefs.getString(_widgetConfigsKey);
    if (configsJson != null) {
      // 간단한 저장 방식 (실제로는 JSON 인코딩이 필요하지만, 여기서는 기본 순서 유지)
      final List<String> savedOrder = prefs.getStringList('${_widgetConfigsKey}_order') ?? [];
      final Map<String, bool> savedVisibility = {};
      for (var widget in DashboardWidget.values) {
        final key = '${_widgetConfigsKey}_${widget.name}_visible';
        savedVisibility[widget.name] = prefs.getBool(key) ?? true;
      }

      if (savedOrder.isNotEmpty) {
        _widgetConfigs = [];
        for (int i = 0; i < savedOrder.length; i++) {
          final widgetName = savedOrder[i];
          final widget = DashboardWidget.values.firstWhere(
            (w) => w.name == widgetName,
            orElse: () => DashboardWidget.profile,
          );
          _widgetConfigs.add(DashboardWidgetConfig(
            widget: widget,
            isVisible: savedVisibility[widgetName] ?? true,
            order: i,
          ));
        }
        // 누락된 위젯 추가
        for (var widget in DashboardWidget.values) {
          if (!savedOrder.contains(widget.name)) {
            _widgetConfigs.add(DashboardWidgetConfig(
              widget: widget,
              isVisible: savedVisibility[widget.name] ?? true,
              order: _widgetConfigs.length,
            ));
          }
        }
      }
    }

    notifyListeners();
  }

  Future<void> setNickname(String nickname) async {
    if (_nickname != nickname) {
      _nickname = nickname;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nicknameKey, _nickname);
    }
  }

  Future<void> setStatusMessage(String statusMessage) async {
    if (_statusMessage != statusMessage) {
      _statusMessage = statusMessage;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_statusMessageKey, _statusMessage);
    }
  }

  Future<void> setProfileImagePath(String? imagePath) async {
    if (_profileImagePath != imagePath) {
      _profileImagePath = imagePath;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      if (imagePath != null) {
        await prefs.setString(_profileImageKey, imagePath);
      } else {
        await prefs.remove(_profileImageKey);
      }
    }
  }

  Future<void> updateWidgetConfigs(List<DashboardWidgetConfig> configs) async {
    _widgetConfigs = configs;
    // 순서 재정렬
    for (int i = 0; i < _widgetConfigs.length; i++) {
      _widgetConfigs[i] = _widgetConfigs[i].copyWith(order: i);
    }
    notifyListeners();
    await _saveWidgetConfigs();
  }

  Future<void> toggleWidgetVisibility(DashboardWidget widget, bool isVisible) async {
    final index = _widgetConfigs.indexWhere((config) => config.widget == widget);
    if (index != -1) {
      _widgetConfigs[index] = _widgetConfigs[index].copyWith(isVisible: isVisible);
      notifyListeners();
      await _saveWidgetConfigs();
    }
  }

  Future<void> _saveWidgetConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final order = _widgetConfigs.map((config) => config.widget.name).toList();
    await prefs.setStringList('${_widgetConfigsKey}_order', order);
    
    for (var config in _widgetConfigs) {
      await prefs.setBool(
        '${_widgetConfigsKey}_${config.widget.name}_visible',
        config.isVisible,
      );
    }
  }

  // 정렬된 위젯 목록 가져오기 (표시되는 것만)
  List<DashboardWidgetConfig> get visibleWidgets {
    return _widgetConfigs.where((config) => config.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  // 위젯이 표시되는지 확인
  bool isWidgetVisible(DashboardWidget widget) {
    final config = _widgetConfigs.firstWhere(
      (config) => config.widget == widget,
      orElse: () => DashboardWidgetConfig(
        widget: widget,
        isVisible: true,
        order: 999,
      ),
    );
    return config.isVisible;
  }
}

