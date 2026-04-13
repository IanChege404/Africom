import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/list_tile/divider_list_tile.dart';
import 'package:afri_commerce/components/network_image_with_loader.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/user_provider.dart';
import 'package:afri_commerce/route/screen_export.dart';

import 'components/profile_card.dart';
import 'components/profile_menu_item_list_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<UserProvider, AuthProvider>(
        builder: (context, userProvider, authProvider, _) {
          final userProfile = userProvider.userProfile;

          return ListView(
            children: [
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  editUserInfoScreenRoute,
                ),
                child: ProfileCard(
                  name: userProfile?.name ?? "Guest User",
                  email: userProfile?.email ?? "No email",
                  imageSrc: userProfile?.profileImage ??
                      "https://i.imgur.com/IXnwbLk.png",
                  press: () => Navigator.pushNamed(
                    context,
                    editUserInfoScreenRoute,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding, vertical: defaultPadding * 1.5),
                child: GestureDetector(
                  onTap: () {},
                  child: const AspectRatio(
                    aspectRatio: 1.8,
                    child: NetworkImageWithLoader(
                        "https://i.imgur.com/dz0BBom.png"),
                  ),
                ),
              ),

              // Shopping Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Text(
                  "Shopping",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              ProfileMenuListTile(
                text: "My Orders",
                svgSrc: "assets/icons/Order.svg",
                press: () {
                  Navigator.pushNamed(context, ordersScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Wishlist",
                svgSrc: "assets/icons/Wishlist.svg",
                press: () {
                  Navigator.pushNamed(context, bookmarkScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Recently Viewed",
                svgSrc: "assets/icons/History.svg",
                press: () {},
                isShowDivider: true,
              ),
              const SizedBox(height: defaultPadding),

              // Account Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Text(
                  "Account",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              ProfileMenuListTile(
                text: "Edit Profile",
                svgSrc: "assets/icons/Profile.svg",
                press: () {
                  Navigator.pushNamed(context, editUserInfoScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Addresses",
                svgSrc: "assets/icons/Address.svg",
                press: () {
                  Navigator.pushNamed(context, addressesScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Payment Methods",
                svgSrc: "assets/icons/card.svg",
                press: () {
                  Navigator.pushNamed(context, emptyPaymentScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Wallet",
                svgSrc: "assets/icons/Wallet.svg",
                press: () {
                  Navigator.pushNamed(context, walletScreenRoute);
                },
                isShowDivider: true,
              ),
              const SizedBox(height: defaultPadding),

              // Preferences Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Text(
                  "Preferences",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              DividerListTileWithTrilingText(
                svgSrc: "assets/icons/Notification.svg",
                title: "Notifications",
                trilingText: "Off",
                press: () {
                  Navigator.pushNamed(context, enableNotificationScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Preferences",
                svgSrc: "assets/icons/Preferences.svg",
                press: () {
                  Navigator.pushNamed(context, preferencesScreenRoute);
                },
                isShowDivider: true,
              ),
              const SizedBox(height: defaultPadding),

              // Settings Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Text(
                  "Settings",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              ProfileMenuListTile(
                text: "Language",
                svgSrc: "assets/icons/Language.svg",
                press: () {
                  Navigator.pushNamed(context, selectLanguageScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Location",
                svgSrc: "assets/icons/Location.svg",
                press: () {},
                isShowDivider: true,
              ),
              const SizedBox(height: defaultPadding),

              // Help & Support Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Text(
                  "Help & Support",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              ProfileMenuListTile(
                text: "Help Centre",
                svgSrc: "assets/icons/Help.svg",
                press: () {
                  Navigator.pushNamed(context, getHelpScreenRoute);
                },
              ),
              ProfileMenuListTile(
                text: "Terms & Privacy",
                svgSrc: "assets/icons/FAQ.svg",
                press: () {
                  Navigator.pushNamed(context, termsOfServicesScreenRoute);
                },
                isShowDivider: true,
              ),
              const SizedBox(height: defaultPadding),

              // Sign Out Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: ListTile(
                  onTap: () => _showSignOutDialog(context, authProvider),
                  minLeadingWidth: 24,
                  leading: SvgPicture.asset(
                    "assets/icons/Logout.svg",
                    height: 24,
                    width: 24,
                    colorFilter: const ColorFilter.mode(
                      Colors.red,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: const Text(
                    "Sign Out",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding * 2),
            ],
          );
        },
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              authProvider.logout();
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                logInScreenRoute,
                (route) => false,
              );
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
