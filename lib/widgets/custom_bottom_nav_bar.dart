import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const activeColor = Color(0xFF2196F3);
    final inactiveColor = isDark ? const Color(0xFFA0A0B2) : const Color(0xFF757575);

    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      elevation: 8,
      //color: isDark ? const Color(0xFF282828) : Colors.white,
      color: Colors.white,
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Left Item: Queue
            InkWell(
              onTap: () => onTap(0),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.queue_music_rounded,
                      size: 26,
                      color: currentIndex == 0 ? activeColor : inactiveColor,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Queue',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: currentIndex == 0 ? FontWeight.bold : FontWeight.normal,
                        color: currentIndex == 0 ? activeColor : inactiveColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Middle Gap for Docked Logo FAB
            const SizedBox(width: 48),

            // Right Item: Settings
            InkWell(
              onTap: () => onTap(2),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.settings_rounded,
                      size: 26,
                      color: currentIndex == 2 ? activeColor : inactiveColor,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: currentIndex == 2 ? FontWeight.bold : FontWeight.normal,
                        color: currentIndex == 2 ? activeColor : inactiveColor,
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
  }
}
