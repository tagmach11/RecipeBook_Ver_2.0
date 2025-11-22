// 한글 초성 검색 유틸리티
class KoreanInitialSearch {
  // 한글 초성 매핑
  static const Map<String, String> _initialMap = {
    'ㄱ': '가-깋',
    'ㄲ': '까-낗',
    'ㄴ': '나-닣',
    'ㄷ': '다-딯',
    'ㄸ': '따-띻',
    'ㄹ': '라-맇',
    'ㅁ': '마-밓',
    'ㅂ': '바-빟',
    'ㅃ': '빠-삫',
    'ㅅ': '사-싷',
    'ㅆ': '싸-앃',
    'ㅇ': '아-잏',
    'ㅈ': '자-짛',
    'ㅉ': '짜-찧',
    'ㅊ': '차-칳',
    'ㅋ': '카-킿',
    'ㅌ': '타-팋',
    'ㅍ': '파-핗',
    'ㅎ': '하-힣',
  };

  // 초성 추출 함수
  static String getInitial(String text) {
    if (text.isEmpty) return '';
    
    final firstChar = text[0];
    final code = firstChar.codeUnitAt(0);
    
    // 한글 유니코드 범위: AC00(가) ~ D7A3(힣)
    if (code >= 0xAC00 && code <= 0xD7A3) {
      final initialCode = (code - 0xAC00) ~/ (21 * 28);
      return String.fromCharCode(0x1100 + initialCode);
    }
    
    return firstChar;
  }

  // 문자열의 초성 문자열 생성 (예: "김치찌개" -> "ㄱㅊㅉㄱ")
  static String getInitials(String text) {
    return text.split('').map((char) => getInitial(char)).join('');
  }

  // 초성 검색 쿼리 생성 (예: "ㄱㅊ" -> ["ㄱ", "ㅊ"])
  static List<String> parseInitialQuery(String query) {
    return query.split('').where((char) => _initialMap.containsKey(char)).toList();
  }

  // 초성 검색 매칭 함수 (부분 매칭 지원)
  static bool matchesInitials(String text, String query) {
    if (query.isEmpty) return true;
    
    final textInitials = getInitials(text);
    final queryInitials = parseInitialQuery(query).join('');
    
    // 초성으로 시작하는지 또는 포함하는지 확인
    return textInitials.contains(queryInitials);
  }

  // 부분 검색 (예: "짜장" → "짜장면", "면" → "짜장면", "파스타")
  static bool matchesPartial(String text, String query) {
    if (query.isEmpty) return true;
    
    // 대소문자 무시하고 부분 매칭
    return text.toLowerCase().contains(query.toLowerCase());
  }

  // 유사도 계산 (레벤슈타인 거리 기반)
  static int _levenshteinDistance(String s1, String s2) {
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    final matrix = List.generate(
      s1.length + 1,
      (i) => List.generate(s2.length + 1, (j) => 0),
    );

    for (int i = 0; i <= s1.length; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= s2.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1,      // deletion
          matrix[i][j - 1] + 1,      // insertion
          matrix[i - 1][j - 1] + cost // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[s1.length][s2.length];
  }

  // 유사도 점수 계산 (0.0 ~ 1.0)
  static double similarity(String text, String query) {
    if (text.isEmpty && query.isEmpty) return 1.0;
    if (text.isEmpty || query.isEmpty) return 0.0;
    
    final distance = _levenshteinDistance(text.toLowerCase(), query.toLowerCase());
    final maxLength = text.length > query.length ? text.length : query.length;
    
    return 1.0 - (distance / maxLength);
  }

  // 종합 검색 매칭 함수
  static bool matches(String text, String query) {
    if (query.trim().isEmpty) return true;
    
    final trimmedQuery = query.trim();
    
    // 1. 부분 검색 (가장 우선)
    if (matchesPartial(text, trimmedQuery)) {
      return true;
    }
    
    // 2. 초성 검색
    if (matchesInitials(text, trimmedQuery)) {
      return true;
    }
    
    return false;
  }

  // 검색 결과에 점수 부여 (정렬용)
  static double getMatchScore(String text, String query) {
    if (query.trim().isEmpty) return 1.0;
    
    final trimmedQuery = query.trim();
    double score = 0.0;
    
    // 정확한 일치
    if (text.toLowerCase() == trimmedQuery.toLowerCase()) {
      score += 100.0;
    }
    // 시작 부분 일치
    else if (text.toLowerCase().startsWith(trimmedQuery.toLowerCase())) {
      score += 50.0;
    }
    // 부분 일치
    else if (matchesPartial(text, trimmedQuery)) {
      score += 30.0;
    }
    // 초성 일치
    if (matchesInitials(text, trimmedQuery)) {
      score += 20.0;
    }
    // 유사도 점수
    score += similarity(text, trimmedQuery) * 10.0;
    
    return score;
  }
}
