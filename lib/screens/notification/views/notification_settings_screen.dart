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
              _buildNotificationGroup(
                context,
                'Order Updates',
                'Keep me updated on my orders, tracking updates, and delivery notifications',
                Icons.local_shipping,
                push: settingsProvider.ordersPush,
                sms: settingsProvider.ordersSms,
                email: settingsProvider.ordersEmail,
                onPushChanged: (value) =>
                    settingsProvider.setOrdersChannels(push: value),
                onSmsChanged: (value) =>
                    settingsProvider.setOrdersChannels(sms: value),
                onEmailChanged: (value) =>
                    settingsProvider.setOrdersChannels(email: value),
              ),
              const SizedBox(height: defaultPadding),
              _buildNotificationGroup(
                context,
                'Promotions',
                'Get notified about sales, discounts, and exclusive offers',
                Icons.local_offer,
                push: settingsProvider.promotionsPush,
                sms: settingsProvider.promotionsSms,
                email: settingsProvider.promotionsEmail,
                onPushChanged: (value) =>
                    settingsProvider.setPromotionsChannels(push: value),
                onSmsChanged: (value) =>
                    settingsProvider.setPromotionsChannels(sms: value),
                onEmailChanged: (value) =>
                    settingsProvider.setPromotionsChannels(email: value),
              ),
              const SizedBox(height: defaultPadding),
              _buildNotificationGroup(
                context,
                'Messages',
                'Receive messages from sellers and customer support',
                Icons.mail,
                push: settingsProvider.messagesPush,
                sms: settingsProvider.messagesSms,
                email: settingsProvider.messagesEmail,
                onPushChanged: (value) =>
                    settingsProvider.setMessagesChannels(push: value),
                onSmsChanged: (value) =>
                    settingsProvider.setMessagesChannels(sms: value),
                onEmailChanged: (value) =>
                    settingsProvider.setMessagesChannels(email: value),
              ),
              const SizedBox(height: defaultPadding),
              _buildNotificationGroup(
                context,
                'System',
                'App updates, security alerts, and maintenance announcements',
                Icons.settings_suggest,
                push: settingsProvider.systemPush,
                sms: settingsProvider.systemSms,
                email: settingsProvider.systemEmail,
                onPushChanged: (value) =>
                    settingsProvider.setSystemChannels(push: value),
                onSmsChanged: (value) =>
                    settingsProvider.setSystemChannels(sms: value),
                onEmailChanged: (value) =>
                    settingsProvider.setSystemChannels(email: value),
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
    String description,
    IconData icon, {
    required bool push,
    required bool sms,
    required bool email,
    required ValueChanged<bool> onPushChanged,
    required ValueChanged<bool> onSmsChanged,
    required ValueChanged<bool> onEmailChanged,
  }) {
    final isAnyEnabled = push || sms || email;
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
                    color: isAnyEnabled
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: isAnyEnabled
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
              ],
            ),
            const SizedBox(height: defaultPadding / 2),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile.adaptive(
                    title: const Text('Push'),
                    contentPadding: EdgeInsets.zero,
                    value: push,
                    onChanged: onPushChanged,
                  ),
                ),
                Expanded(
                  child: SwitchListTile.adaptive(
                    title: const Text('SMS'),
                    contentPadding: EdgeInsets.zero,
                    value: sms,
                    onChanged: onSmsChanged,
                  ),
                ),
                Expanded(
                  child: SwitchListTile.adaptive(
                    title: const Text('Email'),
                    contentPadding: EdgeInsets.zero,
                    value: email,
                    onChanged: onEmailChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
