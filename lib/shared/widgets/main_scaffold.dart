import "package:flutter/material.dart";
import "package:go_router/go_router.dart";

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _indexFromPath(location);
    final showBottomNav = !location.startsWith('/chat');

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: showBottomNav ? _buildBottomNavigationBar(context, currentIndex) : null,
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, int currentIndex) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        height: 72,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Pill container background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2A000000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNavItem(context, index: 0, icon: Icons.home_rounded, label: "主页", active: currentIndex == 0),
                    _buildNavItem(context, index: 1, icon: Icons.pie_chart_rounded, label: "分析", active: currentIndex == 1),
                    const SizedBox(width: 56), // spacer for center button
                    _buildNavItem(context, index: 3, icon: Icons.calendar_month_rounded, label: "日历", active: currentIndex == 3),
                    _buildNavItem(context, index: 4, icon: Icons.person_rounded, label: "个人", active: currentIndex == 4),
                  ],
                ),
              ),
            ),
            // Floating Center FAB
            Positioned(
              top: -20,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => _navigateTo(context, 2),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: Color(0xFF211F26),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x4D211F26),
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chat_bubble_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, {required int index, required IconData icon, required String label, required bool active}) {
    final color = active ? const Color(0xFF211F26) : const Color(0xFFA0A0A5);
    final weight = active ? FontWeight.w600 : FontWeight.w500;
    return GestureDetector(
      onTap: () => _navigateTo(context, index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: weight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _indexFromPath(String path) {
    if (path.startsWith("/chat")) return 2; // Center button index is 2
    if (path.startsWith("/calendar")) return 3;
    if (path.startsWith("/analytics")) return 1;
    if (path.startsWith("/profile")) return 4;
    return 0; // Home is index 0
  }

  void _navigateTo(BuildContext context, int index) {
    const paths = ["/home", "/analytics", "/chat", "/calendar", "/profile"];
    context.go(paths[index]);
  }
}