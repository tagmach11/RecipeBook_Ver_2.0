import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../models/cooking_step.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'dart:async';
import 'dart:math' as math;

class CookingStepScreen extends StatefulWidget {
  final Recipe recipe;
  final int initialStepIndex;

  const CookingStepScreen({
    super.key,
    required this.recipe,
    this.initialStepIndex = 0,
  });

  @override
  State<CookingStepScreen> createState() => _CookingStepScreenState();
}

class _CookingStepScreenState extends State<CookingStepScreen> {
  late int _currentStepIndex;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _currentStepIndex = widget.initialStepIndex;
    final currentStep = _getCurrentStep();
    if (currentStep?.timerSeconds != null) {
      _remainingSeconds = currentStep!.timerSeconds!;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  CookingStep? _getCurrentStep() {
    if (widget.recipe.steps.isEmpty || 
        _currentStepIndex < 0 || 
        _currentStepIndex >= widget.recipe.steps.length) {
      return null;
    }
    return widget.recipe.steps[_currentStepIndex];
  }

  void _startTimer() {
    final step = _getCurrentStep();
    if (step?.timerSeconds == null) return;

    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() {
        _isTimerRunning = false;
        _remainingSeconds = step!.timerSeconds!;
      });
      return;
    }

    setState(() {
      _isTimerRunning = true;
      _remainingSeconds = step!.timerSeconds!;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
        setState(() {
          _isTimerRunning = false;
        });
        // 진동
        HapticFeedback.mediumImpact();
        _showStepCompletedDialog();
      }
    });
  }

  void _showStepCompletedDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 64,
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              const Text(
                'Step Completed',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Move to next step?',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Stay',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _goToNextStep();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8E6C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToPreviousStep() {
    if (_currentStepIndex > 0) {
      _timer?.cancel();
      setState(() {
        _currentStepIndex--;
        final step = _getCurrentStep();
        if (step?.timerSeconds != null) {
          _remainingSeconds = step!.timerSeconds!;
        }
        _isTimerRunning = false;
      });
    }
  }

  void _goToNextStep() {
    if (_currentStepIndex < widget.recipe.steps.length - 1) {
      _timer?.cancel();
      setState(() {
        _currentStepIndex++;
        final step = _getCurrentStep();
        if (step?.timerSeconds != null) {
          _remainingSeconds = step!.timerSeconds!;
        }
        _isTimerRunning = false;
      });
    } else {
      // 마지막 스텝 완료
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('모든 조리 과정이 완료되었습니다! 🎉'),
          backgroundColor: Color(0xFFFF8E6C),
        ),
      );
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double _getProgress() {
    final step = _getCurrentStep();
    if (step?.timerSeconds == null || step!.timerSeconds == 0) return 0.0;
    return 1.0 - (_remainingSeconds / step.timerSeconds!);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        final step = _getCurrentStep();
        
        if (step == null) {
          return Scaffold(
            backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
            body: Center(
              child: Text(
                '스텝을 찾을 수 없습니다',
                style: TextStyle(color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!),
              ),
            ),
          );
        }

        final totalSteps = widget.recipe.steps.length;
        final stepProgress = (_currentStepIndex + 1) / totalSteps;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              onPressed: () => Navigator.pop(context),
            ),
          ),
      body: SafeArea(
        child: Column(
          children: [
            // 상단 Step Indicator
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(
                children: [
                  Text(
                    'Step ${_currentStepIndex + 1} / $totalSteps',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                      color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[700]!.withOpacity(0.6),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Progress bar
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
                      borderRadius: BorderRadius.circular(1),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: stepProgress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF8E6C),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 중앙 원형 타이머
            if (step.timerSeconds != null && step.timerSeconds! > 0) ...[
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _startTimer,
                    child: SizedBox(
                      width: 280,
                      height: 280,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 배경 링
                          Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFFE2D8),
                            ),
                          ),
                          // 프로그레스 링
                          CustomPaint(
                            size: const Size(280, 280),
                            painter: _CircularProgressPainter(
                              progress: _isTimerRunning ? _getProgress() : 0.0,
                              strokeWidth: 12,
                              color: const Color(0xFFFF7A5C),
                            ),
                          ),
                          // 내부 컨텐츠
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isTimerRunning
                                    ? Icons.pause_circle_outline
                                    : Icons.play_circle_outline,
                                size: 40,
                                color: const Color(0xFFFF7A5C),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _formatTime(_remainingSeconds),
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_currentStepIndex + 1} of $totalSteps sessions',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.white.withOpacity(0.55) : Colors.grey[600]!.withOpacity(0.55),
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ] else
              Expanded(
                child: Center(
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFE2D8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check_circle_outline,
                        size: 64,
                        color: Color(0xFFFF7A5C),
                      ),
                    ),
                  ),
                ),
              ),

            // 하단 조리 설명 카드
            Container(
              margin: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2B28) : Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 32,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Text(
                step.description,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // 하단 이전/다음 버튼
            Container(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 이전 버튼
                    GestureDetector(
                      onTap: _currentStepIndex > 0 ? _goToPreviousStep : null,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _currentStepIndex > 0
                              ? (isDark ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.9))
                              : (isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.5)),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 20,
                          color: _currentStepIndex > 0
                              ? (isDark ? Colors.white : const Color(0xFF1A1A1A))
                              : (isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]!),
                        ),
                      ),
                    ),
                    // 다음 버튼
                    GestureDetector(
                      onTap: _currentStepIndex < totalSteps - 1
                          ? _goToNextStep
                          : () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('모든 조리 과정이 완료되었습니다! 🎉'),
                                  backgroundColor: Color(0xFFFF8E6C),
                                ),
                              );
                            },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          size: 20,
                          color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
        );
      },
    );
  }
}

// 원형 프로그레스 페인터
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;

  _CircularProgressPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // 배경 원
    final backgroundPaint = Paint()
      ..color = Colors.transparent
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, backgroundPaint);

    // 프로그레스 원
    if (progress > 0) {
      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2, // 시작점을 상단으로
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.color != color;
  }
}
