import 'package:farmatrade/screens/user_flow/component/farmatrade_bottom_nav_bar.dart';
import 'package:farmatrade/screens/user_flow/notification_screen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FarmaTradeTab _currentTab = FarmaTradeTab.home;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCFF),
      // No bottomNavigationBar slot — nav bar floats via Stack overlay
      body: Stack(
        children: [
          // ── Page content ─────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // ── Top app bar ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logo + wordmark
                      Image.asset(
                        'assets/images/logo_with_word_mark/logo_with_word_mark.png',
                        height: 50,
                        fit: BoxFit.contain,
                        alignment: Alignment.centerLeft,
                      ),

                      // Notification button
                      _NotificationButton(
                        unreadCount: 0,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Body placeholder (future content goes here) ─────────────
                const Expanded(child: SizedBox()),
              ],
            ),
          ),

          // ── Floating bottom nav bar (no bg behind it) ─────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FarmaTradeBottomNavBar(
              currentTab: _currentTab,
              onTabSelected: (tab) => setState(() => _currentTab = tab),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  NOTIFICATION BUTTON
// ════════════════════════════════════════════════════════════════════════════
class _NotificationButton extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onTap;

  const _NotificationButton({
    required this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE9EEF6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF142A4B).withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.notifications_outlined,
              size: 23,
              color: Color(0xFF142A4B),
            ),
            if (unreadCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF35B7), Color(0xFF7554FF)],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
