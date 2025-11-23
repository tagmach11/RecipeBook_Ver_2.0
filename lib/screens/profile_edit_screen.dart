import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:ui' show lerpDouble;
import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late TextEditingController _nicknameController;
  late TextEditingController _statusMessageController;
  String? _tempImagePath;

  @override
  void initState() {
    super.initState();
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    _nicknameController = TextEditingController(text: profileProvider.nickname);
    _statusMessageController = TextEditingController(text: profileProvider.statusMessage);
    _tempImagePath = profileProvider.profileImagePath;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _statusMessageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _tempImagePath = image.path;
      });
    }
  }

  void _saveProfile() {
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    profileProvider.setNickname(_nicknameController.text);
    profileProvider.setStatusMessage(_statusMessageController.text);
    if (_tempImagePath != null) {
      profileProvider.setProfileImagePath(_tempImagePath);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('변경 사항이 적용되었습니다.'),
        backgroundColor: const Color(0xFFFF8F66),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
    
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, ProfileProvider>(
      builder: (context, themeProvider, profileProvider, child) {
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
              '프로필 & 화면 편집',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                letterSpacing: 0.3,
              ),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: _saveProfile,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text(
                    '저장',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFF8F66),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 프로필 정보 수정 섹션
                _buildProfileInfoCard(isDark),
                const SizedBox(height: 32),
                // 마이페이지 구성 요소 편집 섹션
                _buildDashboardEditSection(context, profileProvider, isDark),
              ],
            ),
          ),
        );
      },
    );
  }

  // 프로필 정보 수정 카드
  Widget _buildProfileInfoCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // 프로필 이미지
          GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _tempImagePath != null
                      ? ClipOval(
                          child: Image.file(
                            File(_tempImagePath!),
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Center(
                          child: Text(
                            '👨‍🍳',
                            style: TextStyle(fontSize: 48),
                          ),
                        ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8F66),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 닉네임 수정
          TextFormField(
            controller: _nicknameController,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '닉네임을 입력하세요',
              hintStyle: TextStyle(
                color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
              ),
              border: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                ),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[500]!,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 16),
          // 상태 메시지 수정
          TextFormField(
            controller: _statusMessageController,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '상태 메시지를 입력하세요',
              hintStyle: TextStyle(
                color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
              ),
              border: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                ),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[500]!,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  // 마이페이지 구성 요소 편집 섹션
  Widget _buildDashboardEditSection(
    BuildContext context,
    ProfileProvider profileProvider,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '마이페이지 구성 변경',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '원하는 순서로 정렬하거나 위젯을 추가할 수 있어요.',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 24),
        // 드래그 가능한 위젯 리스트
        _buildDraggableWidgetList(context, profileProvider, isDark),
      ],
    );
  }

  // 드래그 가능한 위젯 리스트
  Widget _buildDraggableWidgetList(
    BuildContext context,
    ProfileProvider profileProvider,
    bool isDark,
  ) {
    final configs = List<DashboardWidgetConfig>.from(profileProvider.widgetConfigs);
    configs.sort((a, b) => a.order.compareTo(b.order));

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: configs.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) {
          newIndex -= 1;
        }
        final item = configs.removeAt(oldIndex);
        configs.insert(newIndex, item);
        // 순서 업데이트
        for (int i = 0; i < configs.length; i++) {
          configs[i] = configs[i].copyWith(order: i);
        }
        profileProvider.updateWidgetConfigs(configs);
      },
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final animValue = Curves.easeInOut.transform(animation.value);
            final elevation = lerpDouble(0, 8, animValue) ?? 0;
            return Material(
              elevation: elevation,
              borderRadius: BorderRadius.circular(24),
              shadowColor: Colors.black.withOpacity(0.3),
              color: Colors.transparent,
              child: child,
            );
          },
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final config = configs[index];
        return _buildWidgetCard(
          key: ValueKey(config.widget),
          config: config,
          profileProvider: profileProvider,
          isDark: isDark,
        );
      },
    );
  }

  // 위젯 카드
  Widget _buildWidgetCard({
    required Key key,
    required DashboardWidgetConfig config,
    required ProfileProvider profileProvider,
    required bool isDark,
  }) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // 아이콘
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F66).withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              config.widget.icon,
              size: 24,
              color: const Color(0xFFFF8F66),
            ),
          ),
          const SizedBox(width: 16),
          // 위젯명
          Expanded(
            child: Text(
              config.widget.label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
              ),
            ),
          ),
          // 드래그 핸들
          Icon(
            Icons.drag_handle,
            size: 24,
            color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]!,
          ),
          const SizedBox(width: 16),
          // 표시/숨기기 토글
          _buildVisibilityToggle(
            isVisible: config.isVisible,
            onChanged: (value) {
              profileProvider.toggleWidgetVisibility(config.widget, value);
            },
          ),
        ],
      ),
    );
  }

  // 표시/숨기기 토글
  Widget _buildVisibilityToggle({
    required bool isVisible,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!isVisible),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isVisible ? const Color(0xFFFF8F66) : const Color(0xFFDCDCDC),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: isVisible ? 22 : 2,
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
}

