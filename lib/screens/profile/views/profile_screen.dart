import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/list_tile/divider_list_tile.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/user_provider.dart';
import 'package:afri_commerce/providers/wallet_provider.dart';

import 'components/profile_card.dart';
import 'components/profile_menu_item_list_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      if (userProvider.userProfile == null && authProvider.user != null) {
        userProvider.createDefaultProfile(
          authProvider.user!.id,
          authProvider.user!.email,
          authProvider.user!.phone ?? '',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer3<UserProvider, AuthProvider, WalletProvider>(
        builder: (context, userProvider, authProvider, walletProvider, _) {
          final userProfile = userProvider.userProfile;

          return ListView(
            children: [
              GestureDetector(
                onTap: () => context.push('/edit-user-info'),
                child: ProfileCard(
                  name: userProfile?.name ?? "Guest User",
                  email: userProfile?.email ?? "No email",
                  imageSrc: userProfile?.profileImage ??
                      "https://i.imgur.com/IXnwbLk.png",
                  press: () => context.push('/edit-user-info'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding, vertical: defaultPadding * 1.5),
                child: Semantics(
                  button: true,
                  label:
                      'Afri Wallet, ${walletProvider.formatCurrency(walletProvider.balance)}',
                  onTap: () => context.push('/wallet'),
                  child: GestureDetector(
                    onTap: () => context.push('/wallet'),
                    child: Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: defaultPadding / 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Afri Wallet',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  walletProvider
                                      .formatCurrency(walletProvider.balance),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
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
                  context.push('/orders');
                },
              ),
              ProfileMenuListTile(
                text: "Wishlist",
                svgSrc: "assets/icons/Wishlist.svg",
                press: () {
                  context.push('/bookmark');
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
                  context.push('/edit-user-info');
                },
              ),
              ProfileMenuListTile(
                text: "Addresses",
                svgSrc: "assets/icons/Address.svg",
                press: () {
                  context.push('/addresses');
                },
              ),
              ProfileMenuListTile(
                text: "Payment Methods",
                svgSrc: "assets/icons/card.svg",
                press: () {
                  context.push('/empty-payment');
                },
              ),
              ProfileMenuListTile(
                text: "Wallet",
                svgSrc: "assets/icons/Wallet.svg",
                press: () {
                  context.push('/wallet');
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
                  context.push('/notification-options');
                },
              ),
              ProfileMenuListTile(
                text: "Preferences",
                svgSrc: "assets/icons/Preferences.svg",
                press: () {
                  context.push('/settings');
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
                  context.push('/select-language');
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
                text: "Support Chat",
                svgSrc: "assets/icons/Chat.svg",
                press: () {
                  context.push('/support_chat');
                },
              ),
              ProfileMenuListTile(
                text: "Help Centre",
                svgSrc: "assets/icons/Help.svg",
                press: () {
                  context.push('/help-centre');
                },
              ),
              ProfileMenuListTile(
                text: "Terms & Privacy",
                svgSrc: "assets/icons/FAQ.svg",
                press: () {
                  context.push('/terms-of-service');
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

              // Delete Account Button (Required by Apple & Google)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: ListTile(
                  onTap: () => _showDeleteAccountDialog(context, authProvider),
                  minLeadingWidth: 24,
                  leading: const Icon(
                    Icons.delete_forever,
                    color: Colors.red,
                    size: 24,
                  ),
                  title: const Text(
                    "Delete Account",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      height: 1,
                    ),
                  ),
                  subtitle: Text(
                    'Permanently delete your account and all data',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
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
              context.go('/login');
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

  void _showDeleteAccountDialog(
      BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This action is permanent and cannot be undone.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text('Deleting your account will:'),
            SizedBox(height: 8),
            Text('• Remove all your personal data'),
            Text('• Delete your order history'),
            Text('• Remove saved addresses and payment methods'),
            Text('• Clear your wallet balance'),
            Text('• Sign you out immediately'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirm Deletion'),
                  content: const Text(
                    'Type "DELETE" to confirm permanent account deletion.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirmed == true && context.mounted) {
                final success = await authProvider.deleteAccount();
                if (context.mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Account deleted successfully'),
                      ),
                    );
                    context.go('/login');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          authProvider.error ?? 'Failed to delete account',
                        ),
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text(
              'Delete Account',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
