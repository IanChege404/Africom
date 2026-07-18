import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:badges/badges.dart' as badges;

class AfriBottomNav extends StatelessWidget {
  const AfriBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartBadgeCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartBadgeCount;

  @override
  Widget build(BuildContext context) {
    Widget icon(String path, {bool badge = false}) {
      final baseIcon =
          SvgPicture.asset(path, height: 22, excludeFromSemantics: true);
      if (!badge || cartBadgeCount <= 0) return baseIcon;
      return Semantics(
        label:
            'Cart, $cartBadgeCount ${cartBadgeCount == 1 ? 'item' : 'items'}',
        child: badges.Badge(
          badgeContent: Text(
            '$cartBadgeCount',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 10,
            ),
          ),
          child: baseIcon,
        ),
      );
    }

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(
            icon: icon('assets/icons/Shop.svg'), label: 'Shop'),
        BottomNavigationBarItem(
            icon: icon('assets/icons/Category.svg'), label: 'Discover'),
        BottomNavigationBarItem(
            icon: icon('assets/icons/Bookmark.svg'), label: 'Bookmark'),
        BottomNavigationBarItem(
            icon: icon('assets/icons/Bag.svg', badge: true), label: 'Cart'),
        BottomNavigationBarItem(
            icon: icon('assets/icons/Profile.svg'), label: 'Profile'),
      ],
    );
  }
}
