import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'fridge_screen.dart';
import 'register_screen.dart';
import 'cart_screen.dart';
import 'my_screen.dart';
import '../providers/theme_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const FridgeScreen(),
    const RegisterScreen(),
    const CartScreen(),
    const MyScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        
        return Scaffold(
          body: _screens[_currentIndex],
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, Icons.home, '홈', isDark, isSelected: _currentIndex == 0),
                    _buildNavItem(1, Icons.search, '냉장고', isDark, isSelected: _currentIndex == 1),
                    _buildNavItem(2, Icons.add_circle, '등록', isDark, isSelected: _currentIndex == 2),
                    _buildNavItem(3, Icons.shopping_cart, '장바구니', isDark, isSelected: _currentIndex == 3),
                    _buildNavItem(4, Icons.person, '마이', isDark, isSelected: _currentIndex == 4),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isDark, {required bool isSelected}) {
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFFFF775E)
                  : (isDark ? Colors.white.withOpacity(0.4) : const Color(0xFF7A7A7A).withOpacity(0.4)),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? const Color(0xFFFF775E)
                    : (isDark ? Colors.white.withOpacity(0.4) : const Color(0xFF7A7A7A).withOpacity(0.4)),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

