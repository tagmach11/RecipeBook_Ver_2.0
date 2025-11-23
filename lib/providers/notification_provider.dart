import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

enum NotificationRepeatCount {
  once('1회'),
  twice('2회'),
  threeTimes('3회'),
  repeat('반복');

  final String label;
  const NotificationRepeatCount(this.label);
}

enum NotificationIntensity {
  soft('부드럽게'),
  normal('보통'),
  strong('강하게');

  final String label;
  const NotificationIntensity(this.label);
}

class NotificationSound {
  final String path;
  final String displayName;

  const NotificationSound({
    required this.path,
    required this.displayName,
  });

  static const List<NotificationSound> availableSounds = [
    NotificationSound(
      path: 'assets/sounds/clock-alarm-8761.mp3',
      displayName: 'Clock Alarm',
    ),
    NotificationSound(
      path: 'assets/sounds/digital-phone-ring-88932.mp3',
      displayName: 'Digital Ring',
    ),
    NotificationSound(
      path: 'assets/sounds/llv-132676.mp3',
      displayName: 'Gentle Bell',
    ),
    NotificationSound(
      path: 'assets/sounds/magical-notification-tone-soft-fantasy-digital-alert-438278.mp3',
      displayName: 'Magical Tone',
    ),
    NotificationSound(
      path: 'assets/sounds/notification-11-294437.mp3',
      displayName: 'Notification 1',
    ),
    NotificationSound(
      path: 'assets/sounds/notification-28-313582.mp3',
      displayName: 'Notification 2',
    ),
    NotificationSound(
      path: 'assets/sounds/notification-31-313552.mp3',
      displayName: 'Notification 3',
    ),
    NotificationSound(
      path: 'assets/sounds/phone-notification-sound-309588.mp3',
      displayName: 'Phone Alert',
    ),
    NotificationSound(
      path: 'assets/sounds/ringtone-029-437512.mp3',
      displayName: 'Ringtone',
    ),
    NotificationSound(
      path: 'assets/sounds/system-notification-04-206493.mp3',
      displayName: 'System Alert',
    ),
    NotificationSound(
      path: 'assets/sounds/tung-tung-wyung-244250.mp3',
      displayName: 'Soft Chime',
    ),
  ];
}

class NotificationProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer(
    playerId: 'notification_player',
  );

  // Cooking Timer Alerts
  bool _timerAlertEnabled = true;
  NotificationRepeatCount _timerRepeatCount = NotificationRepeatCount.once;
  String _timerSoundPath = NotificationSound.availableSounds[0].path;

  // App Notice Alerts
  bool _appNoticeEnabled = true;
  NotificationIntensity _appNoticeIntensity = NotificationIntensity.normal;
  String _appNoticeSoundPath = NotificationSound.availableSounds[3].path;

  // Getters
  bool get timerAlertEnabled => _timerAlertEnabled;
  NotificationRepeatCount get timerRepeatCount => _timerRepeatCount;
  String get timerSoundPath => _timerSoundPath;
  bool get appNoticeEnabled => _appNoticeEnabled;
  NotificationIntensity get appNoticeIntensity => _appNoticeIntensity;
  String get appNoticeSoundPath => _appNoticeSoundPath;

  static const String _timerAlertKey = 'timer_alert_enabled';
  static const String _timerRepeatKey = 'timer_repeat_count';
  static const String _timerSoundKey = 'timer_sound_path';
  static const String _appNoticeKey = 'app_notice_enabled';
  static const String _appIntensityKey = 'app_notice_intensity';
  static const String _appNoticeSoundKey = 'app_notice_sound_path';

  NotificationProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _timerAlertEnabled = prefs.getBool(_timerAlertKey) ?? true;
    final timerRepeatIndex = prefs.getInt(_timerRepeatKey) ?? 0;
    _timerRepeatCount = NotificationRepeatCount.values[timerRepeatIndex.clamp(0, 3)];
    _timerSoundPath = prefs.getString(_timerSoundKey) ?? NotificationSound.availableSounds[0].path;

    _appNoticeEnabled = prefs.getBool(_appNoticeKey) ?? true;
    final appIntensityIndex = prefs.getInt(_appIntensityKey) ?? 1;
    _appNoticeIntensity = NotificationIntensity.values[appIntensityIndex.clamp(0, 2)];
    _appNoticeSoundPath = prefs.getString(_appNoticeSoundKey) ?? NotificationSound.availableSounds[3].path;

    notifyListeners();
  }

  Future<void> setTimerAlertEnabled(bool enabled) async {
    if (_timerAlertEnabled != enabled) {
      _timerAlertEnabled = enabled;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_timerAlertKey, _timerAlertEnabled);
    }
  }

  Future<void> setTimerRepeatCount(NotificationRepeatCount count) async {
    if (_timerRepeatCount != count) {
      _timerRepeatCount = count;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_timerRepeatKey, count.index);
    }
  }

  Future<void> setAppNoticeEnabled(bool enabled) async {
    if (_appNoticeEnabled != enabled) {
      _appNoticeEnabled = enabled;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_appNoticeKey, _appNoticeEnabled);
    }
  }

  Future<void> setAppNoticeIntensity(NotificationIntensity intensity) async {
    if (_appNoticeIntensity != intensity) {
      _appNoticeIntensity = intensity;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_appIntensityKey, intensity.index);
    }
  }

  Future<void> setTimerSound(String soundPath) async {
    if (_timerSoundPath != soundPath) {
      _timerSoundPath = soundPath;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_timerSoundKey, _timerSoundPath);
    }
  }

  Future<void> setAppNoticeSound(String soundPath) async {
    if (_appNoticeSoundPath != soundPath) {
      _appNoticeSoundPath = soundPath;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_appNoticeSoundKey, _appNoticeSoundPath);
    }
  }

  // 알림음 재생 (미리듣기)
  Future<void> playSound(String soundPath, {NotificationIntensity? intensity}) async {
    try {
      // 이전 재생 중지
      await _audioPlayer.stop();
      await Future.delayed(const Duration(milliseconds: 100)); // 약간의 딜레이
      
      // 경로 처리: assets/sounds/xxx.mp3 -> sounds/xxx.mp3
      String assetPath = soundPath;
      if (assetPath.startsWith('assets/')) {
        assetPath = assetPath.substring(7); // 'assets/' 제거 (7글자)
      }
      
      // 알림 강도에 따른 볼륨 설정 (차이를 더 명확하게)
      double volume = 1.0;
      if (intensity != null) {
        switch (intensity) {
          case NotificationIntensity.soft:
            volume = 0.3; // 부드럽게: 30% 볼륨 (더 조용하게)
            break;
          case NotificationIntensity.normal:
            volume = 0.65; // 보통: 65% 볼륨
            break;
          case NotificationIntensity.strong:
            volume = 1.0; // 강하게: 100% 볼륨
            break;
        }
      }
      
      debugPrint('알림음 재생 시도: $assetPath (볼륨: ${(volume * 100).toInt()}%)');
      
      // 볼륨을 먼저 설정
      await _audioPlayer.setVolume(volume);
      
      // AssetSource로 재생 (경로는 'assets/' 없이)
      await _audioPlayer.play(AssetSource(assetPath));
      
      debugPrint('알림음 재생 요청 완료');
      
      // 강도에 따른 반복 재생 (강하게만)
      if (intensity == NotificationIntensity.strong) {
        // 2초 후 한 번 더 재생
        Future.delayed(const Duration(seconds: 2), () async {
          try {
            await _audioPlayer.play(AssetSource(assetPath));
            await _audioPlayer.setVolume(volume);
          } catch (e) {
            debugPrint('반복 재생 오류: $e');
          }
        });
      }
    } catch (e, stackTrace) {
      debugPrint('알림음 재생 오류: $e');
      debugPrint('스택 트레이스: $stackTrace');
      debugPrint('원본 경로: $soundPath');
    }
  }

  // 알림음 정지
  Future<void> stopSound() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      debugPrint('알림음 정지 오류: $e');
    }
  }

  // 타이머 알림음 재생 (알림 횟수 적용) - 실제 타이머 종료 시 사용
  Future<void> playTimerSound() async {
    if (!_timerAlertEnabled) return;
    await _playTimerSoundWithCount(_timerSoundPath, _timerRepeatCount);
  }

  // 타이머 알림음 미리듣기 (알림 횟수 적용)
  Future<void> playTimerSoundPreview() async {
    await _playTimerSoundWithCount(_timerSoundPath, _timerRepeatCount);
  }

  // 알림 횟수에 따라 재생하는 내부 메서드
  Future<void> _playTimerSoundWithCount(String soundPath, NotificationRepeatCount repeatCount) async {
    // 알림 횟수에 따라 재생
    switch (repeatCount) {
      case NotificationRepeatCount.once:
        // 1회만 재생
        await playSound(soundPath);
        break;
      case NotificationRepeatCount.twice:
        // 2회 재생 (2초 간격)
        await playSound(soundPath);
        await Future.delayed(const Duration(seconds: 2));
        await playSound(soundPath);
        break;
      case NotificationRepeatCount.threeTimes:
        // 3회 재생 (2초 간격)
        await playSound(soundPath);
        await Future.delayed(const Duration(seconds: 2));
        await playSound(soundPath);
        await Future.delayed(const Duration(seconds: 2));
        await playSound(soundPath);
        break;
      case NotificationRepeatCount.repeat:
        // 반복 재생 (3초 간격으로 계속 반복)
        _playRepeatingSound(soundPath);
        break;
    }
  }

  // 반복 재생 (백그라운드에서 실행)
  void _playRepeatingSound(String soundPath) {
    Future.delayed(Duration.zero, () async {
      int count = 0;
      while (count < 20) { // 최대 20회까지 반복 (무한 반복 방지)
        await playSound(soundPath);
        await Future.delayed(const Duration(seconds: 3));
        count++;
      }
    });
  }

  // 앱 공지 알림음 재생 (알림 강도 적용)
  Future<void> playAppNoticeSound() async {
    if (_appNoticeEnabled) {
      await playSound(_appNoticeSoundPath, intensity: _appNoticeIntensity);
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

