import 'package:axon_ally_frontend/models/conversation.dart';
import 'package:axon_ally_frontend/screens/main/chat_screen.dart';
import 'package:axon_ally_frontend/services/auth/auth_service.dart';
import 'package:axon_ally_frontend/services/chat/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _signOut(BuildContext context) {
    Provider.of<AuthService>(context, listen: false).signOut();
  }

  @override
  Widget build(BuildContext context) {
    // --- FIX: Get user and service from Provider in the build method ---
    // This ensures the widget rebuilds when auth state changes.
    final authService = Provider.of<AuthService>(context);
    final User? user = authService.currentUser;
    final ChatService chatService = ChatService();
    // --- END FIX ---

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: "Sign Out",
            onPressed: () => _signOut(context),
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              children: [
                if (user != null)
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        backgroundImage: (user.photoURL != null)
                            ? NetworkImage(user.photoURL!)
                            : null,
                        child: (user.photoURL == null)
                            ? Text(
                                user.displayName?.isNotEmpty == true
                                    ? user.displayName!
                                        .substring(0, 1)
                                        .toUpperCase()
                                    : user.email!.substring(0, 1).toUpperCase(),
                                style:
                                    Theme.of(context).textTheme.headlineMedium)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                user.displayName ??
                                    user.email?.split('@')[0] ??
                                    'User',
                                style: Theme.of(context).textTheme.titleLarge),
                            Text(user.email ?? '',
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                Text("Your Journey",
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                StreamBuilder<List<Conversation>>(
                  stream: chatService.getConversations(),
                  builder: (context, snapshot) {
                    final conversationCount =
                        snapshot.hasData ? snapshot.data!.length : 0;
                    return Row(
                      children: [
                        Expanded(
                            child: _StatCard(
                                icon: Icons.chat_bubble_outline,
                                title: "Conversations",
                                value: conversationCount.toString(),
                                color: Colors.purple)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0),
            child: Divider(height: 20),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text("Recent Conversations",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: StreamBuilder<List<Conversation>>(
              stream: chatService.getConversations(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text("No conversation history yet."));
                }
                final conversations = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final convo = conversations[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      child: ListTile(
                        title: Text(convo.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        subtitle: Text(convo.lastMessage,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Text(DateFormat.yMd().format(convo.timestamp),
                            style: Theme.of(context).textTheme.bodySmall),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    ChatScreen(conversation: convo)),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Helper widget for the stat card.
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  const _StatCard(
      {required this.icon,
      required this.title,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.1),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withOpacity(0.2))),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ]),
      ),
    );
  }
}
