import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../models/ingredient.dart';
import '../models/cooking_step.dart';

class RecipeProvider with ChangeNotifier {
  List<Recipe> _recipes = [];
  bool _initialized = false;

  RecipeProvider() {
    _initializeExampleRecipes();
  }

  void _initializeExampleRecipes() {
    if (_initialized) return;
    _initialized = true;

    // 예시 레시피: 김치찌개
    final kimchiJjigae = Recipe(
      id: 'example_kimchi_jjigae',
      title: '김치찌개',
      description: '따뜻하고 시원한 김치찌개입니다. 추운 날씨에 최고예요!',
      imageUrl: 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=800&q=80',
      ingredients: [
        Ingredient(
          id: 'ing1',
          name: '김치',
          emoji: '🥬',
          quantity: 200,
          unit: 'g',
        ),
        Ingredient(
          id: 'ing2',
          name: '돼지고기',
          emoji: '🥩',
          quantity: 150,
          unit: 'g',
        ),
        Ingredient(
          id: 'ing3',
          name: '양파',
          emoji: '🧅',
          quantity: 1,
          unit: '개',
        ),
        Ingredient(
          id: 'ing4',
          name: '대파',
          emoji: '🧅',
          quantity: 1,
          unit: '대',
        ),
        Ingredient(
          id: 'ing5',
          name: '마늘',
          emoji: '🧄',
          quantity: 3,
          unit: '쪽',
        ),
        Ingredient(
          id: 'ing6',
          name: '고춧가루',
          emoji: '🌶️',
          quantity: 1,
          unit: '큰술',
        ),
        Ingredient(
          id: 'ing7',
          name: '된장',
          emoji: '🥘',
          quantity: 1,
          unit: '작은술',
        ),
        Ingredient(
          id: 'ing8',
          name: '물',
          emoji: '🥛',
          quantity: 500,
          unit: 'ml',
        ),
      ],
      instructions: '김치찌개는 기본적으로 김치와 돼지고기를 넣고 끓이는 요리입니다. 고춧가루와 된장으로 간을 맞추면 더욱 맛있어요!',
      cookingTimeMinutes: 30,
      calories: 350,
      servings: 2,
      steps: [
        CookingStep(
          id: 'step1',
          stepNumber: 1,
          description: '돼지고기를 한입 크기로 썰어 준비합니다.',
          tip: '돼지고기는 목살이나 앞다리살이 좋아요',
        ),
        CookingStep(
          id: 'step2',
          stepNumber: 2,
          description: '김치는 적당한 크기로 썰고, 양파와 대파도 준비합니다.',
        ),
        CookingStep(
          id: 'step3',
          stepNumber: 3,
          description: '팬에 돼지고기를 볶다가 김치를 넣고 함께 볶습니다.',
          tip: '김치가 약간 갈색이 될 때까지 볶으면 더 맛있어요',
          timerSeconds: 180, // 3분
        ),
        CookingStep(
          id: 'step4',
          stepNumber: 4,
          description: '물을 넣고 끓인 후 고춧가루와 된장으로 간을 맞춥니다.',
          timerSeconds: 300, // 5분
        ),
        CookingStep(
          id: 'step5',
          stepNumber: 5,
          description: '양파와 대파를 넣고 한 번 더 끓여 완성합니다.',
          tip: '대파는 마지막에 넣어야 아삭한 식감을 유지할 수 있어요',
          timerSeconds: 120, // 2분
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    _recipes.add(kimchiJjigae);

    // 한식: 비빔밥
    final bibimbap = Recipe(
      id: 'example_bibimbap',
      title: '비빔밥',
      description: '신선한 야채와 고추장이 어우러진 건강한 한식입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80',
      ingredients: [
        Ingredient(id: 'bib1', name: '밥', emoji: '🍚', quantity: 1, unit: '공기'),
        Ingredient(id: 'bib2', name: '나물', emoji: '🥗', quantity: 100, unit: 'g'),
        Ingredient(id: 'bib3', name: '고추장', emoji: '🌶️', quantity: 2, unit: '큰술'),
        Ingredient(id: 'bib4', name: '계란', emoji: '🥚', quantity: 1, unit: '개'),
      ],
      instructions: '밥 위에 나물을 올리고 고추장과 계란을 넣어 비빕니다.',
      cookingTimeMinutes: 20,
      calories: 450,
      servings: 1,
      steps: [
        CookingStep(id: 'bib_step1', stepNumber: 1, description: '밥을 준비합니다.'),
        CookingStep(id: 'bib_step2', stepNumber: 2, description: '나물을 밥 위에 올립니다.'),
        CookingStep(id: 'bib_step3', stepNumber: 3, description: '고추장과 계란을 넣고 비빕니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    );

    // 중식: 짜장면
    final jjajangmyeon = Recipe(
      id: 'example_jjajangmyeon',
      title: '짜장면',
      description: '달콤하고 진한 짜장 소스가 일품인 중화요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80',
      ingredients: [
        Ingredient(id: 'jj1', name: '면', emoji: '🍜', quantity: 200, unit: 'g'),
        Ingredient(id: 'jj2', name: '춘장', emoji: '🥫', quantity: 3, unit: '큰술'),
        Ingredient(id: 'jj3', name: '돼지고기', emoji: '🥩', quantity: 100, unit: 'g'),
        Ingredient(id: 'jj4', name: '양파', emoji: '🧅', quantity: 1, unit: '개'),
        Ingredient(id: 'jj5', name: '오이', emoji: '🥒', quantity: 1, unit: '개'),
      ],
      instructions: '춘장을 볶아 소스를 만들고 면과 함께 볶아 완성합니다.',
      cookingTimeMinutes: 25,
      calories: 520,
      servings: 1,
      steps: [
        CookingStep(id: 'jj_step1', stepNumber: 1, description: '춘장을 볶아 소스를 만듭니다.'),
        CookingStep(id: 'jj_step2', stepNumber: 2, description: '돼지고기와 양파를 볶습니다.'),
        CookingStep(id: 'jj_step3', stepNumber: 3, description: '면을 삶아 소스와 함께 볶습니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    );

    // 일식: 초밥
    final sushi = Recipe(
      id: 'example_sushi',
      title: '초밥',
      description: '신선한 생선과 밥이 만나 만든 일본의 대표 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1579587013326-3d6c0d0c8a96?w=800&q=80',
      ingredients: [
        Ingredient(id: 'su1', name: '밥', emoji: '🍚', quantity: 200, unit: 'g'),
        Ingredient(id: 'su2', name: '생선회', emoji: '🐟', quantity: 100, unit: 'g'),
        Ingredient(id: 'su3', name: '초밥초', emoji: '🍶', quantity: 2, unit: '큰술'),
        Ingredient(id: 'su4', name: '와사비', emoji: '🌿', quantity: 1, unit: '작은술'),
      ],
      instructions: '밥에 초밥초를 넣고 생선회를 올려 초밥을 만듭니다.',
      cookingTimeMinutes: 30,
      calories: 280,
      servings: 2,
      steps: [
        CookingStep(id: 'su_step1', stepNumber: 1, description: '밥에 초밥초를 넣어 식힙니다.'),
        CookingStep(id: 'su_step2', stepNumber: 2, description: '생선회를 준비합니다.'),
        CookingStep(id: 'su_step3', stepNumber: 3, description: '밥 위에 생선회를 올려 초밥을 만듭니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    );

    // 양식: 파스타
    final pasta = Recipe(
      id: 'example_pasta',
      title: '크림 파스타',
      description: '부드럽고 고소한 크림 소스가 일품인 이탈리아 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800&q=80',
      ingredients: [
        Ingredient(id: 'pa1', name: '파스타', emoji: '🍝', quantity: 200, unit: 'g'),
        Ingredient(id: 'pa2', name: '크림', emoji: '🥛', quantity: 200, unit: 'ml'),
        Ingredient(id: 'pa3', name: '베이컨', emoji: '🥓', quantity: 100, unit: 'g'),
        Ingredient(id: 'pa4', name: '양파', emoji: '🧅', quantity: 1, unit: '개'),
        Ingredient(id: 'pa5', name: '마늘', emoji: '🧄', quantity: 3, unit: '쪽'),
      ],
      instructions: '파스타를 삶고 크림 소스를 만들어 함께 볶아 완성합니다.',
      cookingTimeMinutes: 20,
      calories: 480,
      servings: 2,
      steps: [
        CookingStep(id: 'pa_step1', stepNumber: 1, description: '파스타를 삶습니다.', timerSeconds: 600),
        CookingStep(id: 'pa_step2', stepNumber: 2, description: '베이컨과 양파를 볶습니다.'),
        CookingStep(id: 'pa_step3', stepNumber: 3, description: '크림을 넣고 소스를 만듭니다.'),
        CookingStep(id: 'pa_step4', stepNumber: 4, description: '파스타와 소스를 함께 볶아 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    );

    _recipes.addAll([bibimbap, jjajangmyeon, sushi, pasta]);

    // 한식 추가 레시피들
    final bulgogi = Recipe(
      id: 'example_bulgogi',
      title: '불고기',
      description: '달콤한 양념에 재운 고기가 부드럽고 맛있는 한국의 대표 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80',
      ingredients: [
        Ingredient(id: 'bul1', name: '소고기', emoji: '🥩', quantity: 300, unit: 'g'),
        Ingredient(id: 'bul2', name: '양파', emoji: '🧅', quantity: 1, unit: '개'),
        Ingredient(id: 'bul3', name: '대파', emoji: '🧅', quantity: 2, unit: '대'),
        Ingredient(id: 'bul4', name: '설탕', emoji: '🍬', quantity: 2, unit: '큰술'),
        Ingredient(id: 'bul5', name: '간장', emoji: '🫙', quantity: 3, unit: '큰술'),
      ],
      instructions: '고기를 양념에 재운 후 팬에 볶아 완성합니다.',
      cookingTimeMinutes: 25,
      calories: 380,
      servings: 2,
      steps: [
        CookingStep(id: 'bul_step1', stepNumber: 1, description: '고기를 양념에 재웁니다.'),
        CookingStep(id: 'bul_step2', stepNumber: 2, description: '팬에 고기를 볶습니다.', timerSeconds: 300),
        CookingStep(id: 'bul_step3', stepNumber: 3, description: '양파와 대파를 넣고 볶아 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    );

    final doenjangJjigae = Recipe(
      id: 'example_doenjang_jjigae',
      title: '된장찌개',
      description: '구수한 된장의 깊은 맛이 일품인 한국의 대표 찌개입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1574894709920-11b28e7367e3?w=800&q=80',
      ingredients: [
        Ingredient(id: 'doe1', name: '된장', emoji: '🥘', quantity: 2, unit: '큰술'),
        Ingredient(id: 'doe2', name: '두부', emoji: '🧈', quantity: 100, unit: 'g'),
        Ingredient(id: 'doe3', name: '호박', emoji: '🎃', quantity: 1, unit: '개'),
        Ingredient(id: 'doe4', name: '양파', emoji: '🧅', quantity: 1, unit: '개'),
        Ingredient(id: 'doe5', name: '고춧가루', emoji: '🌶️', quantity: 1, unit: '작은술'),
      ],
      instructions: '된장을 풀어 끓인 후 두부와 야채를 넣어 완성합니다.',
      cookingTimeMinutes: 20,
      calories: 180,
      servings: 2,
      steps: [
        CookingStep(id: 'doe_step1', stepNumber: 1, description: '된장을 물에 풀어 끓입니다.'),
        CookingStep(id: 'doe_step2', stepNumber: 2, description: '두부와 야채를 넣고 끓입니다.', timerSeconds: 600),
        CookingStep(id: 'doe_step3', stepNumber: 3, description: '고춧가루로 간을 맞춰 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    );

    final tteokbokki = Recipe(
      id: 'example_tteokbokki',
      title: '떡볶이',
      description: '쫄깃한 떡과 매콤달콤한 양념이 일품인 한국의 길거리 음식입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80',
      ingredients: [
        Ingredient(id: 'tte1', name: '떡', emoji: '🍡', quantity: 200, unit: 'g'),
        Ingredient(id: 'tte2', name: '고추장', emoji: '🌶️', quantity: 2, unit: '큰술'),
        Ingredient(id: 'tte3', name: '어묵', emoji: '🍢', quantity: 100, unit: 'g'),
        Ingredient(id: 'tte4', name: '대파', emoji: '🧅', quantity: 1, unit: '대'),
        Ingredient(id: 'tte5', name: '설탕', emoji: '🍬', quantity: 1, unit: '큰술'),
      ],
      instructions: '떡과 어묵을 고추장 양념에 볶아 완성합니다.',
      cookingTimeMinutes: 15,
      calories: 320,
      servings: 2,
      steps: [
        CookingStep(id: 'tte_step1', stepNumber: 1, description: '고추장 양념을 만듭니다.'),
        CookingStep(id: 'tte_step2', stepNumber: 2, description: '떡과 어묵을 넣고 볶습니다.', timerSeconds: 300),
        CookingStep(id: 'tte_step3', stepNumber: 3, description: '대파를 넣고 마무리합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    );

    // 중식 추가 레시피들
    final tangsuyuk = Recipe(
      id: 'example_tangsuyuk',
      title: '탕수육',
      description: '바삭한 튀김과 새콤달콤한 소스가 일품인 중화요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80',
      ingredients: [
        Ingredient(id: 'tan1', name: '돼지고기', emoji: '🥩', quantity: 200, unit: 'g'),
        Ingredient(id: 'tan2', name: '전분', emoji: '🌾', quantity: 100, unit: 'g'),
        Ingredient(id: 'tan3', name: '식초', emoji: '🍶', quantity: 2, unit: '큰술'),
        Ingredient(id: 'tan4', name: '설탕', emoji: '🍬', quantity: 3, unit: '큰술'),
        Ingredient(id: 'tan5', name: '파인애플', emoji: '🍍', quantity: 50, unit: 'g'),
      ],
      instructions: '고기를 튀긴 후 새콤달콤한 소스를 만들어 함께 볶습니다.',
      cookingTimeMinutes: 30,
      calories: 450,
      servings: 2,
      steps: [
        CookingStep(id: 'tan_step1', stepNumber: 1, description: '고기를 전분에 묻혀 튀깁니다.', timerSeconds: 600),
        CookingStep(id: 'tan_step2', stepNumber: 2, description: '소스를 만듭니다.'),
        CookingStep(id: 'tan_step3', stepNumber: 3, description: '튀긴 고기와 소스를 함께 볶습니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 9)),
    );

    final mapadubu = Recipe(
      id: 'example_mapadubu',
      title: '마파두부',
      description: '부드러운 두부와 매콤한 양념이 일품인 중국 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80',
      ingredients: [
        Ingredient(id: 'map1', name: '두부', emoji: '🧈', quantity: 300, unit: 'g'),
        Ingredient(id: 'map2', name: '돼지고기', emoji: '🥩', quantity: 100, unit: 'g'),
        Ingredient(id: 'map3', name: '고추장', emoji: '🌶️', quantity: 2, unit: '큰술'),
        Ingredient(id: 'map4', name: '대파', emoji: '🧅', quantity: 1, unit: '대'),
        Ingredient(id: 'map5', name: '마늘', emoji: '🧄', quantity: 2, unit: '쪽'),
      ],
      instructions: '두부와 돼지고기를 매콤한 양념에 볶아 완성합니다.',
      cookingTimeMinutes: 20,
      calories: 280,
      servings: 2,
      steps: [
        CookingStep(id: 'map_step1', stepNumber: 1, description: '두부를 준비합니다.'),
        CookingStep(id: 'map_step2', stepNumber: 2, description: '돼지고기를 볶습니다.'),
        CookingStep(id: 'map_step3', stepNumber: 3, description: '두부와 양념을 넣고 볶아 완성합니다.', timerSeconds: 300),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    );

    final jjambbong = Recipe(
      id: 'example_jjambbong',
      title: '짬뽕',
      description: '매콤하고 시원한 해물이 가득한 중화요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80',
      ingredients: [
        Ingredient(id: 'jja1', name: '면', emoji: '🍜', quantity: 200, unit: 'g'),
        Ingredient(id: 'jja2', name: '해물', emoji: '🦐', quantity: 150, unit: 'g'),
        Ingredient(id: 'jja3', name: '고춧가루', emoji: '🌶️', quantity: 2, unit: '큰술'),
        Ingredient(id: 'jja4', name: '양파', emoji: '🧅', quantity: 1, unit: '개'),
        Ingredient(id: 'jja5', name: '대파', emoji: '🧅', quantity: 1, unit: '대'),
      ],
      instructions: '해물과 야채를 볶아 매콤한 국물을 만들고 면을 넣어 완성합니다.',
      cookingTimeMinutes: 25,
      calories: 420,
      servings: 1,
      steps: [
        CookingStep(id: 'jja_step1', stepNumber: 1, description: '해물과 야채를 볶습니다.'),
        CookingStep(id: 'jja_step2', stepNumber: 2, description: '매콤한 국물을 만듭니다.', timerSeconds: 600),
        CookingStep(id: 'jja_step3', stepNumber: 3, description: '면을 넣고 끓여 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 11)),
    );

    // 일식 추가 레시피들
    final tonkatsu = Recipe(
      id: 'example_tonkatsu',
      title: '돈까스',
      description: '바삭한 튀김과 부드러운 고기가 일품인 일본의 대표 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1579587013326-3d6c0d0c8a96?w=800&q=80',
      ingredients: [
        Ingredient(id: 'ton1', name: '돼지고기', emoji: '🥩', quantity: 200, unit: 'g'),
        Ingredient(id: 'ton2', name: '빵가루', emoji: '🍞', quantity: 100, unit: 'g'),
        Ingredient(id: 'ton3', name: '계란', emoji: '🥚', quantity: 2, unit: '개'),
        Ingredient(id: 'ton4', name: '밀가루', emoji: '🌾', quantity: 50, unit: 'g'),
        Ingredient(id: 'ton5', name: '양배추', emoji: '🥬', quantity: 100, unit: 'g'),
      ],
      instructions: '고기를 튀긴 후 양배추와 함께 완성합니다.',
      cookingTimeMinutes: 30,
      calories: 520,
      servings: 1,
      steps: [
        CookingStep(id: 'ton_step1', stepNumber: 1, description: '고기를 밀가루, 계란, 빵가루 순으로 묻힙니다.'),
        CookingStep(id: 'ton_step2', stepNumber: 2, description: '고기를 튀깁니다.', timerSeconds: 600),
        CookingStep(id: 'ton_step3', stepNumber: 3, description: '양배추와 함께 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
    );

    final udon = Recipe(
      id: 'example_udon',
      title: '우동',
      description: '쫄깃한 면과 깔끔한 국물이 일품인 일본의 대표 면 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1579587013326-3d6c0d0c8a96?w=800&q=80',
      ingredients: [
        Ingredient(id: 'udo1', name: '우동면', emoji: '🍜', quantity: 200, unit: 'g'),
        Ingredient(id: 'udo2', name: '다시마', emoji: '🌊', quantity: 10, unit: 'g'),
        Ingredient(id: 'udo3', name: '가쓰오부시', emoji: '🐟', quantity: 20, unit: 'g'),
        Ingredient(id: 'udo4', name: '대파', emoji: '🧅', quantity: 1, unit: '대'),
        Ingredient(id: 'udo5', name: '계란', emoji: '🥚', quantity: 1, unit: '개'),
      ],
      instructions: '국물을 만들고 우동면을 넣어 완성합니다.',
      cookingTimeMinutes: 20,
      calories: 350,
      servings: 1,
      steps: [
        CookingStep(id: 'udo_step1', stepNumber: 1, description: '다시마와 가쓰오부시로 국물을 만듭니다.', timerSeconds: 600),
        CookingStep(id: 'udo_step2', stepNumber: 2, description: '우동면을 삶습니다.', timerSeconds: 300),
        CookingStep(id: 'udo_step3', stepNumber: 3, description: '국물에 면을 넣고 대파와 계란을 올려 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 13)),
    );

    final ramen = Recipe(
      id: 'example_ramen',
      title: '라멘',
      description: '진한 국물과 쫄깃한 면이 일품인 일본의 대표 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1579587013326-3d6c0d0c8a96?w=800&q=80',
      ingredients: [
        Ingredient(id: 'ram1', name: '라멘면', emoji: '🍜', quantity: 200, unit: 'g'),
        Ingredient(id: 'ram2', name: '돼지고기', emoji: '🥩', quantity: 100, unit: 'g'),
        Ingredient(id: 'ram3', name: '계란', emoji: '🥚', quantity: 1, unit: '개'),
        Ingredient(id: 'ram4', name: '대파', emoji: '🧅', quantity: 1, unit: '대'),
        Ingredient(id: 'ram5', name: '미소', emoji: '🥘', quantity: 2, unit: '큰술'),
      ],
      instructions: '진한 국물을 만들고 면과 토핑을 올려 완성합니다.',
      cookingTimeMinutes: 25,
      calories: 480,
      servings: 1,
      steps: [
        CookingStep(id: 'ram_step1', stepNumber: 1, description: '돼지고기로 국물을 만듭니다.', timerSeconds: 900),
        CookingStep(id: 'ram_step2', stepNumber: 2, description: '라멘면을 삶습니다.', timerSeconds: 180),
        CookingStep(id: 'ram_step3', stepNumber: 3, description: '국물에 면을 넣고 토핑을 올려 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
    );

    // 양식 추가 레시피들
    final steak = Recipe(
      id: 'example_steak',
      title: '스테이크',
      description: '부드럽고 육즙이 풍부한 고급스러운 서양 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80',
      ingredients: [
        Ingredient(id: 'ste1', name: '소고기', emoji: '🥩', quantity: 200, unit: 'g'),
        Ingredient(id: 'ste2', name: '버터', emoji: '🧈', quantity: 30, unit: 'g'),
        Ingredient(id: 'ste3', name: '마늘', emoji: '🧄', quantity: 3, unit: '쪽'),
        Ingredient(id: 'ste4', name: '로즈마리', emoji: '🌿', quantity: 2, unit: '줄기'),
        Ingredient(id: 'ste5', name: '소금', emoji: '🧂', quantity: 1, unit: '작은술'),
      ],
      instructions: '고기를 구워 부드럽고 육즙이 풍부하게 완성합니다.',
      cookingTimeMinutes: 15,
      calories: 450,
      servings: 1,
      steps: [
        CookingStep(id: 'ste_step1', stepNumber: 1, description: '고기를 소금과 후추로 양념합니다.'),
        CookingStep(id: 'ste_step2', stepNumber: 2, description: '팬에 고기를 구웁니다.', timerSeconds: 600),
        CookingStep(id: 'ste_step3', stepNumber: 3, description: '버터와 마늘, 로즈마리를 넣고 마무리합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    );

    final pizza = Recipe(
      id: 'example_pizza',
      title: '피자',
      description: '바삭한 도우와 풍부한 토핑이 일품인 이탈리아 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800&q=80',
      ingredients: [
        Ingredient(id: 'piz1', name: '도우', emoji: '🍕', quantity: 200, unit: 'g'),
        Ingredient(id: 'piz2', name: '토마토소스', emoji: '🍅', quantity: 100, unit: 'ml'),
        Ingredient(id: 'piz3', name: '치즈', emoji: '🧀', quantity: 150, unit: 'g'),
        Ingredient(id: 'piz4', name: '페퍼로니', emoji: '🌶️', quantity: 50, unit: 'g'),
        Ingredient(id: 'piz5', name: '올리브', emoji: '🫒', quantity: 30, unit: 'g'),
      ],
      instructions: '도우에 소스와 토핑을 올려 오븐에서 구워 완성합니다.',
      cookingTimeMinutes: 20,
      calories: 380,
      servings: 2,
      steps: [
        CookingStep(id: 'piz_step1', stepNumber: 1, description: '도우를 펴고 토마토소스를 바릅니다.'),
        CookingStep(id: 'piz_step2', stepNumber: 2, description: '치즈와 토핑을 올립니다.'),
        CookingStep(id: 'piz_step3', stepNumber: 3, description: '오븐에서 구워 완성합니다.', timerSeconds: 900),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 16)),
    );

    final salad = Recipe(
      id: 'example_salad',
      title: '시저 샐러드',
      description: '신선한 야채와 고소한 드레싱이 일품인 건강한 서양 요리입니다.',
      imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80',
      ingredients: [
        Ingredient(id: 'sal1', name: '양상추', emoji: '🥬', quantity: 200, unit: 'g'),
        Ingredient(id: 'sal2', name: '치킨', emoji: '🍗', quantity: 150, unit: 'g'),
        Ingredient(id: 'sal3', name: '크루통', emoji: '🍞', quantity: 50, unit: 'g'),
        Ingredient(id: 'sal4', name: '파마산치즈', emoji: '🧀', quantity: 30, unit: 'g'),
        Ingredient(id: 'sal5', name: '시저드레싱', emoji: '🥗', quantity: 50, unit: 'ml'),
      ],
      instructions: '신선한 야채와 구운 치킨을 드레싱과 함께 완성합니다.',
      cookingTimeMinutes: 15,
      calories: 320,
      servings: 1,
      steps: [
        CookingStep(id: 'sal_step1', stepNumber: 1, description: '치킨을 구워 준비합니다.', timerSeconds: 600),
        CookingStep(id: 'sal_step2', stepNumber: 2, description: '양상추를 준비합니다.'),
        CookingStep(id: 'sal_step3', stepNumber: 3, description: '모든 재료를 섞고 드레싱을 뿌려 완성합니다.'),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 17)),
    );

    _recipes.addAll([
      bulgogi, doenjangJjigae, tteokbokki, // 한식 추가
      tangsuyuk, mapadubu, jjambbong, // 중식 추가
      tonkatsu, udon, ramen, // 일식 추가
      steak, pizza, salad, // 양식 추가
    ]);
  }

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  void addRecipe(Recipe recipe) {
    _recipes.add(recipe);
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }

  Recipe? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }
}

