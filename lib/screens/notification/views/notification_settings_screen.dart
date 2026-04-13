import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/settings_provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          return ListView(
            padding: const EdgeInsets.all(defaultPadding),
            children: [
              Text(
                'Manage your notification preferences',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
              const SizedBox(height: defaultPadding * 1.5),
              // Order Updates Section
              _buildNotificationGroup(
                context,
                'Order Updates',
                'order-updates',
                settingsProvider.orderUpdatesEnabled,
                (value) => settingsProvider.toggleOrderUpdates(value),
                'Keep me updated on my orders, tracking updates, and delivery notifications',
                Icons.local_shipping,
              ),
              const SizedBox(height: defaultPadding),
              // Promotions Section
              _buildNotificationGroup(
                context,
                'Promotions',
                'promotions',
                settingsProvider.promotionsEnabled,
                (value) => settingsProvider.togglePromotions(value),
                'Get notified about sales, discounts, and exclusive offers',
                Icons.local_offer,
              ),
              const SizedBox(height: defaultPadding),
              // New Arrivals Section
              _buildNotificationGroup(
                context,
                'New Arrivals',
                'new-arrivals',
                settingsProvider.newArrivalsEnabled,
                (value) => settingsProvider.toggleNewArrivals(value),
                'Be the first to know about new products in your favorite categories',
                Icons.fiber_new,
              ),
              const SizedBox(height: defaultPadding),
              // Messages Section
              _buildNotificationGroup(
                context,
                'Messages',
                'messages',
                settingsProvider.messagesEnabled,
                (value) => settingsProvider.toggleMessages(value),
                'Receive messages from sellers and customer support',
                Icons.mail,
              ),
              const SizedBox(height: defaultPadding * 2),
              // Save button (for visual confirmation)
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings saved successfully'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text('Save Settings'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationGroup(
    BuildContext context,
    String title,
    String id,
    bool isEnabled,
    Function(bool) onChanged,
    String description,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: isEnabled
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: isEnabled
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
                const SizedBox(width: defaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                Switch(
                  value: isEnabled,
                  onChanged: onChanged,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
