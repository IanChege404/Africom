import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/providers/auth_provider.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.password,
  });

  final String name;
  final String phone;
  final String password;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _selectedAvatar = 0;
  late final TextEditingController _displayNameController;

  static const List<IconData> _avatarOptions = [
    Icons.person,
    Icons.face,
    Icons.emoji_emotions,
    Icons.style,
    Icons.sports_esports,
    Icons.favorite,
  ];

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AfriLocalizations.of(context);
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(loc.profileSetupTitle),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.profileSetupTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  const Text('Pick an avatar and confirm profile details.'),
                  const SizedBox(height: defaultPadding * 1.5),
                  Center(
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        _avatarOptions[_selectedAvatar],
                        size: 42,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                  GridView.builder(
                    shrinkWrap: true,
                    itemCount: _avatarOptions.length,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: defaultPadding,
                      crossAxisSpacing: defaultPadding,
                      childAspectRatio: 1.7,
                    ),
                    itemBuilder: (context, index) {
                      final isSelected = index == _selectedAvatar;
                      return InkWell(
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                        onTap: () {
                          setState(() {
                            _selectedAvatar = index;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(defaultBorderRadious),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).dividerColor,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Icon(
                            _avatarOptions[index],
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).iconTheme.color,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: defaultPadding),
                  TextField(
                    controller: _displayNameController,
                    decoration: const InputDecoration(
                      labelText: 'Display Name',
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                  TextFormField(
                    initialValue: widget.phone,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authProvider.isLoading
                          ? null
                          : () async {
                              final displayName =
                                  _displayNameController.text.trim();
                              if (displayName.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('Please enter a display name'),
                                  ),
                                );
                                return;
                              }

                              await authProvider.signup(
                                displayName,
                                widget.phone,
                                widget.password,
                              );

                              if (!mounted) return;
                              if (authProvider.error == null) {
                                context.push('/otp');
                              }
                            },
                      child: authProvider.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continue to Verification'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
