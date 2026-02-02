import 'package:flutter/material.dart';
// --- THE FIX ---
import 'package:flutter_markdown/flutter_markdown.dart';
// --- END FIX ---

class ChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const ChatBubble({
    super.key,
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: isUser ? theme.colorScheme.primary : theme.colorScheme.secondary,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft:
              isUser ? const Radius.circular(20) : const Radius.circular(4),
          bottomRight:
              isUser ? const Radius.circular(4) : const Radius.circular(20),
        ),
      ),
      child: isUser
          ? Text(
              text,
              style: TextStyle(color: theme.colorScheme.onPrimary),
            )
          : MarkdownBody(
              data: text,
              styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                p: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
            ),
    );
  }
}
