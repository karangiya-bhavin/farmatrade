import 'package:flutter/material.dart';

/// The five tabs in the FarmaTrade bottom navigation bar.
enum FarmaTradeTab { home, explore, add, orders, profile }

/// A floating pill-shaped bottom navigation bar matching the FarmaTrade design:
/// dark (#232A34) background with a soft pink/purple gradient border glow,
/// five icon tabs, and the active tab highlighted inside a white circle.
///
/// Usage:
/// ```dart
/// FarmaTradeBottomNavBar(
///   currentTab: _currentTab,
///   onTabSelected: (tab) => setState(() => _currentTab = tab),
/// )
/// ```
class FarmaTradeBottomNavBar extends StatelessWidget {
  final FarmaTradeTab currentTab;
  final ValueChanged<FarmaTradeTab> onTabSelected;

  const FarmaTradeBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  static const Color _barColor = Color(0xFF1E2329);
  static const Color _activeIconColor = Color(0xFF232A34);
  static const Color _inactiveIconColor = Color(0xFFB0B8C4);

  static const List<_NavItem> _items = [
    _NavItem(
      tab: FarmaTradeTab.home,
      icon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      tab: FarmaTradeTab.explore,
      icon: Icons.eco_rounded,
      label: 'Explore',
    ),
    _NavItem(
      tab: FarmaTradeTab.add,
      icon: Icons.add_circle_outline_rounded,
      label: 'Add',
    ),
    _NavItem(
      tab: FarmaTradeTab.orders,
      icon: Icons.inventory_2_outlined,
      label: 'Orders',
    ),
    _NavItem(
      tab: FarmaTradeTab.profile,
      icon: Icons.person_outline_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF35B7), Color(0xFF7554FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: BoxDecoration(
            color: _barColor,
            borderRadius: BorderRadius.circular(38),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _items.map((item) {
              final isActive = item.tab == currentTab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTabSelected(item.tab),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        width: isActive ? 44 : 36,
                        height: isActive ? 44 : 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive ? Colors.white : Colors.transparent,
                        ),
                        child: Center(
                          child: Icon(
                            item.icon,
                            size: isActive ? 22 : 22,
                            color: isActive
                                ? _activeIconColor
                                : _inactiveIconColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
      ),
    );
  }
}

class _NavItem {
  final FarmaTradeTab tab;
  final IconData icon;
  final String label;

  const _NavItem({
    required this.tab,
    required this.icon,
    required this.label,
  });
}
