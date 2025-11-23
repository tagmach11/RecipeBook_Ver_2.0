// 예시 레시피 데이터 생성 코드
// 이 파일은 예시로만 사용되며, 실제 앱에서는 사용되지 않습니다.

import 'lib/models/recipe.dart';
import 'lib/models/ingredient.dart';
import 'lib/models/cooking_step.dart';

// 예시 레시피: 김치찌개
final exampleRecipe = Recipe(
  id: '1',
  title: '김치찌개',
  description: '따뜻하고 시원한 김치찌개입니다. 추운 날씨에 최고예요!',
  ingredients: [
    Ingredient(
      id: '1',
      name: '김치',
      emoji: '🥬',
      quantity: 200,
      unit: 'g',
    ),
    Ingredient(
      id: '2',
      name: '돼지고기',
      emoji: '🥩',
      quantity: 150,
      unit: 'g',
    ),
    Ingredient(
      id: '3',
      name: '양파',
      emoji: '🧅',
      quantity: 1,
      unit: '개',
    ),
    Ingredient(
      id: '4',
      name: '대파',
      emoji: '🧅',
      quantity: 1,
      unit: '대',
    ),
    Ingredient(
      id: '5',
      name: '마늘',
      emoji: '🧄',
      quantity: 3,
      unit: '쪽',
    ),
    Ingredient(
      id: '6',
      name: '고춧가루',
      emoji: '🌶️',
      quantity: 1,
      unit: '큰술',
    ),
    Ingredient(
      id: '7',
      name: '된장',
      emoji: '🥘',
      quantity: 1,
      unit: '작은술',
    ),
    Ingredient(
      id: '8',
      name: '물',
      emoji: '🥛',
      quantity: 500,
      unit: 'ml',
    ),
  ],
  instructions: '김치찌개는 기본적으로 김치와 돼지고기를 넣고 끓이는 요리입니다. 고춧가루와 된장으로 간을 맞추면 더욱 맛있어요!',
  steps: [
    CookingStep(
      id: '1',
      stepNumber: 1,
      description: '돼지고기를 한입 크기로 썰어 준비합니다.',
      tip: '돼지고기는 목살이나 앞다리살이 좋아요',
    ),
    CookingStep(
      id: '2',
      stepNumber: 2,
      description: '김치는 적당한 크기로 썰고, 양파와 대파도 준비합니다.',
    ),
    CookingStep(
      id: '3',
      stepNumber: 3,
      description: '팬에 돼지고기를 볶다가 김치를 넣고 함께 볶습니다.',
      tip: '김치가 약간 갈색이 될 때까지 볶으면 더 맛있어요',
    ),
    CookingStep(
      id: '4',
      stepNumber: 4,
      description: '물을 넣고 끓인 후 고춧가루와 된장으로 간을 맞춥니다.',
    ),
    CookingStep(
      id: '5',
      stepNumber: 5,
      description: '양파와 대파를 넣고 한 번 더 끓여 완성합니다.',
      tip: '대파는 마지막에 넣어야 아삭한 식감을 유지할 수 있어요',
    ),
  ],
  createdAt: DateTime.now(),
);



