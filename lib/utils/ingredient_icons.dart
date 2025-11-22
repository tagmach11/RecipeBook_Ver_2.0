class IngredientIcons {
  // 재료명에 따른 이모지 매핑
  static final Map<String, String> _iconMap = {
    '양파': '🧅',
    '마늘': '🧄',
    '계란': '🥚',
    '달걀': '🥚',
    '우유': '🥛',
    '버터': '🧈',
    '치즈': '🧀',
    '빵': '🍞',
    '고기': '🥩',
    '닭고기': '🍗',
    '돼지고기': '🥩',
    '소고기': '🥩',
    '생선': '🐟',
    '새우': '🦐',
    '토마토': '🍅',
    '당근': '🥕',
    '감자': '🥔',
    '양배추': '🥬',
    '상추': '🥬',
    '시금치': '🥬',
    '브로콜리': '🥦',
    '파': '🧅',
    '대파': '🧅',
    '고추': '🌶️',
    '후추': '🌶️',
    '소금': '🧂',
    '설탕': '🍬',
    '밀가루': '🌾',
    '쌀': '🌾',
    '파스타': '🍝',
    '라면': '🍜',
    '밥': '🍚',
    '국수': '🍜',
    '두부': '🧈',
    '콩': '🫘',
    '옥수수': '🌽',
    '버섯': '🍄',
    '피망': '🫑',
    '파프리카': '🫑',
    '오이': '🥒',
    '가지': '🍆',
    '호박': '🎃',
    '바나나': '🍌',
    '사과': '🍎',
    '딸기': '🍓',
    '레몬': '🍋',
    '오렌지': '🍊',
    '기타': '🥘',
  };

  static String getIcon(String ingredientName) {
    // 대소문자 구분 없이 검색
    final lowerName = ingredientName.toLowerCase().trim();
    
    // 정확한 매칭 먼저 시도
    if (_iconMap.containsKey(ingredientName)) {
      return _iconMap[ingredientName]!;
    }
    
    // 부분 매칭 시도
    for (var entry in _iconMap.entries) {
      if (lowerName.contains(entry.key.toLowerCase()) || 
          entry.key.toLowerCase().contains(lowerName)) {
        return entry.value;
      }
    }
    
    // 기본 아이콘
    return '🥘';
  }
}

