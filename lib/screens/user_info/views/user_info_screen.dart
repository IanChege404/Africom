import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/user_provider.dart';

class UserInfoScreen extends StatelessWidget {
  const UserInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Information'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/edit-user-info'),
            tooltip: 'Edit profile',
          ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final profile = userProvider.userProfile;

          if (profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: defaultPadding * 2),
                  Text(
                    'No profile information',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: defaultPadding),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text('Set Up Profile'),
                    onPressed: () => context.push('/edit-user-info'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                children: [
                  // Avatar section
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      backgroundImage: profile.profileImage != null
                          ? NetworkImage(profile.profileImage!)
                          : null,
                      child: profile.profileImage == null
                          ? Icon(
                              Icons.person,
                              size: 50,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 2),

                  // Info Cards
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            context: context,
                            label: 'Name',
                            value: profile.name,
                            icon: Icons.person,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            context: context,
                            label: 'Email',
                            value: profile.email,
                            icon: Icons.email,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            context: context,
                            label: 'Phone',
                            value: profile.phone ?? 'Not specified',
                            icon: Icons.phone,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            context: context,
                            label: 'Date of Birth',
                            value: profile.dateOfBirth ?? 'Not specified',
                            icon: Icons.cake,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            context: context,
                            label: 'Gender',
                            value: profile.gender ?? 'Not specified',
                            icon: Icons.wc,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 2),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      onPressed: () => context.push('/edit-user-info'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: defaultPadding / 2),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: 20,
          ),
          const SizedBox(width: defaultPadding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: (Theme.of(context).textTheme.labelSmall!).copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
