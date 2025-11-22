class CookingStep {
  final String id;
  final int stepNumber;
  final String description;
  final String? imageUrl;
  final String? tip;
  final int? timerSeconds; // 타이머 시간 (초 단위)

  CookingStep({
    required this.id,
    required this.stepNumber,
    required this.description,
    this.imageUrl,
    this.tip,
    this.timerSeconds,
  });

  CookingStep copyWith({
    String? id,
    int? stepNumber,
    String? description,
    String? imageUrl,
    String? tip,
    int? timerSeconds,
  }) {
    return CookingStep(
      id: id ?? this.id,
      stepNumber: stepNumber ?? this.stepNumber,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      tip: tip ?? this.tip,
      timerSeconds: timerSeconds ?? this.timerSeconds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stepNumber': stepNumber,
      'description': description,
      'imageUrl': imageUrl,
      'tip': tip,
      'timerSeconds': timerSeconds,
    };
  }

  factory CookingStep.fromJson(Map<String, dynamic> json) {
    return CookingStep(
      id: json['id'] as String,
      stepNumber: json['stepNumber'] as int,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String?,
      tip: json['tip'] as String?,
      timerSeconds: json['timerSeconds'] as int?,
    );
  }

  String get timerFormatted {
    if (timerSeconds == null) return '';
    final minutes = timerSeconds! ~/ 60;
    final seconds = timerSeconds! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

