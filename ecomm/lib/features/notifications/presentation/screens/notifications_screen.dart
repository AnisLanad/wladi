import 'package:flutter/material.dart';

import '../../../../shared/widgets/empty_state.dart';

/// Écran « Notifications » — contenu livré par le Module 10.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: const EmptyState(
      icon: Icons.notifications_none_rounded,
      title: 'Notifications',
      message: 'Cet écran arrive bientôt.',
    ),
  );
}
