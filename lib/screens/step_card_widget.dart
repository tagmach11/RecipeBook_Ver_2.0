import 'package:flutter/material.dart';
import '../models/cooking_step.dart';
import '../theme/app_theme.dart';

class StepCard extends StatefulWidget {
  final CookingStep step;
  final int index;
  final Function(CookingStep) onUpdate;
  final VoidCallback onRemove;

  const StepCard({
    required Key key,
    required this.step,
    required this.index,
    required this.onUpdate,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<StepCard> {
  late TextEditingController _descriptionController;
  late TextEditingController _tipController;
  late TextEditingController _timerMinutesController;
  late TextEditingController _timerSecondsController;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.step.description);
    _tipController = TextEditingController(text: widget.step.tip ?? '');
    final timerSeconds = widget.step.timerSeconds ?? 0;
    _timerMinutesController = TextEditingController(
      text: timerSeconds > 0 ? '${timerSeconds ~/ 60}' : '',
    );
    _timerSecondsController = TextEditingController(
      text: timerSeconds > 0 ? '${timerSeconds % 60}' : '',
    );
    _descriptionController.addListener(_onDescriptionChanged);
    _tipController.addListener(_onTipChanged);
    _timerMinutesController.addListener(_onTimerChanged);
    _timerSecondsController.addListener(_onTimerChanged);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _tipController.dispose();
    _timerMinutesController.dispose();
    _timerSecondsController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged() {
    widget.onUpdate(widget.step.copyWith(description: _descriptionController.text));
  }

  void _onTipChanged() {
    widget.onUpdate(widget.step.copyWith(tip: _tipController.text.isEmpty ? null : _tipController.text));
  }

  void _onTimerChanged() {
    final minutes = int.tryParse(_timerMinutesController.text) ?? 0;
    final seconds = int.tryParse(_timerSecondsController.text) ?? 0;
    final totalSeconds = minutes * 60 + seconds;
    widget.onUpdate(widget.step.copyWith(
      timerSeconds: totalSeconds > 0 ? totalSeconds : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.beigeLight,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.brownMedium,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${widget.step.stepNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              title: TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  hintText: '스텝 설명을 입력하세요',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.brownDark,
                ),
                maxLines: null,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    color: AppTheme.brownMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: widget.onRemove,
                    color: Colors.red,
                  ),
                ],
              ),
            ),
            if (_isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    const Divider(),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _tipController,
                      decoration: InputDecoration(
                        labelText: '팁 (선택)',
                        hintText: '이 스텝에 대한 팁이나 주의사항을 입력하세요',
                        prefixIcon: const Icon(Icons.lightbulb_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _timerMinutesController,
                            decoration: InputDecoration(
                              labelText: '타이머 (분)',
                              hintText: '0',
                              prefixIcon: const Icon(Icons.timer_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _timerSecondsController,
                            decoration: InputDecoration(
                              labelText: '타이머 (초)',
                              hintText: '0',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.brownMedium.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: AppTheme.brownMedium, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '드래그하여 순서를 변경할 수 있습니다',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

