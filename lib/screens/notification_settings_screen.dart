import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../providers/theme_provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, NotificationProvider>(
      builder: (context, themeProvider, notificationProvider, child) {
        final isDark = themeProvider.isDarkMode;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1E1D1A) : const Color(0xFFFDFBF8),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              '알림 설정',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                letterSpacing: 0.3,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cooking Timer Alerts
                _buildTimerAlertCard(context, notificationProvider, isDark),
                const SizedBox(height: 16),
                // App Notice Alerts
                _buildAppNoticeCard(context, notificationProvider, isDark),
              ],
            ),
          ),
        );
      },
    );
  }

  // Cooking Timer Alerts Card
  Widget _buildTimerAlertCard(
    BuildContext context,
    NotificationProvider provider,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8F66).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.timer_outlined,
                  size: 24,
                  color: Color(0xFFFF8F66),
                ),
              ),
              const SizedBox(width: 16),
              // Title & Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '요리 타이머 알림',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '타이머 종료 시 알림 받기',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? Colors.white.withOpacity(0.6)
                            : Colors.grey[600]!,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              // iOS Toggle
              _buildIOSToggle(
                value: provider.timerAlertEnabled,
                onChanged: (value) => provider.setTimerAlertEnabled(value),
              ),
            ],
          ),
          // Sub-options (visible when toggle is ON)
          if (provider.timerAlertEnabled) ...[
            const SizedBox(height: 20),
            Divider(
              height: 1,
              thickness: 1,
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            ),
            const SizedBox(height: 16),
            Text(
              '알림 횟수',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white.withOpacity(0.7)
                    : Colors.grey[700]!,
              ),
            ),
            const SizedBox(height: 12),
            // Pill buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: NotificationRepeatCount.values.map((count) {
                final isSelected = provider.timerRepeatCount == count;
                return _buildPillButton(
                  label: count.label,
                  isSelected: isSelected,
                  isDark: isDark,
                  onTap: () => provider.setTimerRepeatCount(count),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              '알림음',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white.withOpacity(0.7)
                    : Colors.grey[700]!,
              ),
            ),
            const SizedBox(height: 12),
            _buildSoundSelector(
              context: context,
              selectedPath: provider.timerSoundPath,
              sounds: NotificationSound.availableSounds,
              onSoundSelected: (sound) => provider.setTimerSound(sound.path),
              onPlaySound: (sound) => provider.playTimerSoundPreview(),
              isDark: isDark,
            ),
          ],
        ],
      ),
    );
  }

  // App Notice Alerts Card
  Widget _buildAppNoticeCard(
    BuildContext context,
    NotificationProvider provider,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF6BC7B8).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  size: 24,
                  color: Color(0xFF6BC7B8),
                ),
              ),
              const SizedBox(width: 16),
              // Title & Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '앱 공지 알림',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '중요 공지 및 업데이트 알림',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? Colors.white.withOpacity(0.6)
                            : Colors.grey[600]!,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              // iOS Toggle
              _buildIOSToggle(
                value: provider.appNoticeEnabled,
                onChanged: (value) => provider.setAppNoticeEnabled(value),
              ),
            ],
          ),
          // Sub-options (visible when toggle is ON)
          if (provider.appNoticeEnabled) ...[
            const SizedBox(height: 20),
            Divider(
              height: 1,
              thickness: 1,
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            ),
            const SizedBox(height: 16),
            Text(
              '알림 강도',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white.withOpacity(0.7)
                    : Colors.grey[700]!,
              ),
            ),
            const SizedBox(height: 12),
            // Pill buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: NotificationIntensity.values.map((intensity) {
                final isSelected = provider.appNoticeIntensity == intensity;
                return _buildPillButton(
                  label: intensity.label,
                  isSelected: isSelected,
                  isDark: isDark,
                  onTap: () => provider.setAppNoticeIntensity(intensity),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              '알림음',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white.withOpacity(0.7)
                    : Colors.grey[700]!,
              ),
            ),
            const SizedBox(height: 12),
            _buildSoundSelector(
              context: context,
              selectedPath: provider.appNoticeSoundPath,
              sounds: NotificationSound.availableSounds,
              onSoundSelected: (sound) => provider.setAppNoticeSound(sound.path),
              onPlaySound: (sound) => provider.playSound(sound.path, intensity: provider.appNoticeIntensity),
              intensity: provider.appNoticeIntensity,
              isDark: isDark,
            ),
          ],
        ],
      ),
    );
  }

  // iOS-style Toggle
  Widget _buildIOSToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: value ? const Color(0xFFFF8F66) : const Color(0xFFDCDCDC),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 22 : 2,
              top: 2,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Pill Button
  Widget _buildPillButton({
    required String label,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFF8F66)
              : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey[100]!),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFF8F66)
                : (isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!),
            width: isSelected ? 0 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!),
          ),
        ),
      ),
    );
  }

  // Sound Selector
  Widget _buildSoundSelector({
    required BuildContext context,
    required String selectedPath,
    required List<NotificationSound> sounds,
    required Function(NotificationSound) onSoundSelected,
    required Function(NotificationSound) onPlaySound,
    NotificationIntensity? intensity,
    required bool isDark,
  }) {
    final selectedSound = sounds.firstWhere(
      (sound) => sound.path == selectedPath,
      orElse: () => sounds[0],
    );

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _showSoundPicker(
              context: context,
              selectedPath: selectedPath,
              sounds: sounds,
              onSoundSelected: onSoundSelected,
              onPlaySound: onPlaySound,
              intensity: intensity,
              isDark: isDark,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50]!,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.15) : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.music_note_outlined,
                    size: 20,
                    color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[600]!,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      selectedSound.displayName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // 미리듣기 버튼
        GestureDetector(
          onTap: () => onPlaySound(selectedSound),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F66),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF8F66).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  // Sound Picker Dialog
  void _showSoundPicker({
    required BuildContext context,
    required String selectedPath,
    required List<NotificationSound> sounds,
    required Function(NotificationSound) onSoundSelected,
    required Function(NotificationSound) onPlaySound,
    NotificationIntensity? intensity,
    required bool isDark,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[300]!,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                '알림음 선택',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: sounds.length,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemBuilder: (context, index) {
                  final sound = sounds[index];
                  final isSelected = sound.path == selectedPath;
                  return _buildSoundOptionTile(
                    sound: sound,
                    isSelected: isSelected,
                    isDark: isDark,
                    onTap: () {
                      onSoundSelected(sound);
                      Navigator.pop(context);
                    },
                    onPlay: () {
                      // intensity가 있으면 함께 전달 (알림음 목록에서 재생할 때도 적용)
                      if (intensity != null) {
                        // Provider에 직접 접근하여 알림 강도 적용
                        final provider = Provider.of<NotificationProvider>(context, listen: false);
                        provider.playSound(sound.path, intensity: intensity);
                      } else {
                        onPlaySound(sound);
                      }
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Sound Option Tile
  Widget _buildSoundOptionTile({
    required NotificationSound sound,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
    required VoidCallback onPlay,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFFF8F66).withOpacity(0.15)
            : (isDark ? Colors.white.withOpacity(0.05) : Colors.transparent),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? const Color(0xFFFF8F66)
              : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFF8F66).withOpacity(0.2)
                    : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey[100]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.music_note,
                size: 20,
                color: isSelected
                    ? const Color(0xFFFF8F66)
                    : (isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Text(
                sound.displayName,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? (isDark ? const Color(0xFFFF8F66) : const Color(0xFFFF8F66))
                      : (isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A)),
                ),
              ),
            ),
          ),
          // 미리듣기 버튼
          GestureDetector(
            onTap: onPlay,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFF8F66).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.play_arrow,
                size: 18,
                color: Color(0xFFFF8F66),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isSelected)
            Icon(
              Icons.check_circle,
              size: 24,
              color: const Color(0xFFFF8F66),
            ),
        ],
      ),
    );
  }
}

