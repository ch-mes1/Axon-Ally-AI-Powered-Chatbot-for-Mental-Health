import 'package:axon_ally_frontend/api/api_service.dart';
import 'package:axon_ally_frontend/components/chat_bubble.dart';
import 'package:axon_ally_frontend/models/chat_message.dart';
import 'package:axon_ally_frontend/models/conversation.dart';
import 'package:axon_ally_frontend/screens/main/home_screen.dart';
import 'package:axon_ally_frontend/services/chat/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChatScreen extends StatefulWidget {
  final Conversation? conversation;
  const ChatScreen({super.key, this.conversation});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ChatService _chatService = ChatService();
  final ApiService _apiService = ApiService();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _conversationId;

  // Future to track the initial loading of messages
  Future<void>? _loadMessagesFuture;

  @override
  void initState() {
    super.initState();
    if (widget.conversation != null) {
      _conversationId = widget.conversation!.id;
      // Assign the future to be used by the FutureBuilder
      _loadMessagesFuture = _loadInitialMessages();
    }
  }

  // --- FIX: Correctly loads initial messages for an existing chat ---
  Future<void> _loadInitialMessages() async {
    if (_conversationId == null) return;
    // Get messages once and add them to the local list
    final initialMessages =
        await _chatService.getMessages(_conversationId!).first;
    _messages.addAll(initialMessages); // Stream provides them reversed already
  }
  // --- END FIX ---

  void _addMessage(ChatMessage message, {bool saveToDb = true}) {
    // Insert at the beginning of the list for the reversed AnimatedList
    _messages.insert(0, message);
    _listKey.currentState
        ?.insertItem(0, duration: const Duration(milliseconds: 400));

    if (saveToDb && _conversationId != null) {
      _chatService.sendMessage(_conversationId!, message.text,
          isUser: message.isUser);
    }
  }

  void _sendMessage() async {
    final userMessageText = _messageController.text.trim();
    if (userMessageText.isEmpty) return;

    HapticFeedback.mediumImpact();
    _messageController.clear();
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userMessage = ChatMessage(
        text: userMessageText,
        isUser: true,
        timestamp: DateTime.now(),
        uid: currentUser.uid);

    setState(() => _isLoading = true);

    try {
      String currentConversationId;

      if (_conversationId == null) {
        currentConversationId =
            await _chatService.createNewConversation(userMessageText);
        if (mounted) setState(() => _conversationId = currentConversationId);
        _addMessage(userMessage, saveToDb: false); // Add to UI only
        await _chatService.sendMessage(currentConversationId, userMessageText,
            isUser: true);
      } else {
        currentConversationId = _conversationId!;
        _addMessage(userMessage, saveToDb: false);
        await _chatService.sendMessage(currentConversationId, userMessageText,
            isUser: true);
      }

      final historyForApi = _messages.reversed
          .map((msg) =>
              {'role': msg.isUser ? 'user' : 'assistant', 'content': msg.text})
          .toList();

      final botResponseText =
          await _apiService.getChatbotResponse(userMessageText, historyForApi);
      final botMessage = ChatMessage(
          text: botResponseText,
          isUser: false,
          timestamp: DateTime.now(),
          uid: "assistant");

      _addMessage(botMessage, saveToDb: false);
      await _chatService.sendMessage(currentConversationId, botResponseText,
          isUser: false);
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      final errorBotMessage = ChatMessage(
          text: "Sorry, an error occurred: $errorMessage",
          isUser: false,
          timestamp: DateTime.now(),
          uid: "assistant");
      _addMessage(errorBotMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.conversation != null,
        title: Image.asset('assets/images/logo_bgr.png', height: 85),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: "Start New Chat",
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _conversationId == null
                ? _buildWelcomeView()
                // --- FIX: Use FutureBuilder to handle initial loading ---
                : FutureBuilder(
                    future: _loadMessagesFuture,
                    builder: (context, snapshot) {
                      // While messages are loading, show a spinner
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      // After loading is complete, display the AnimatedList
                      return AnimatedList(
                        key: _listKey,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        initialItemCount: _messages.length,
                        itemBuilder: (context, index, animation) {
                          final message = _messages[index];
                          return GestureDetector(
                            onLongPress: () {
                              Clipboard.setData(
                                  ClipboardData(text: message.text));

                              HapticFeedback.mediumImpact();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Message copied to clipboard"),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            // The original animated bubble is now the child of the detector
                            child: FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                        begin: const Offset(0.0, 0.2),
                                        end: Offset.zero)
                                    .animate(animation),
                                child: Align(
                                  alignment: message.isUser
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: ChatBubble(
                                      text: message.text,
                                      isUser: message.isUser),
                                ),
                              ),
                            ),
                          );
                          // --- END of EDIT ---
                        },
                      );
                    },
                  ),
          ),
          if (_isLoading) _buildTypingIndicator(),
          _buildMessageInput(),
        ],
      ),
    );
  }
  // --- WIDGET BUILDER METHODS ---

  Widget _buildWelcomeView() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("How are you feeling today?",
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text("I'm here to listen and support you. What's on your mind?",
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text("Try asking about:",
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: [
              _buildSuggestionChip("I'm feeling anxious today"),
              _buildSuggestionChip("Help me practice gratitude"),
              _buildSuggestionChip("I need breathing exercises"),
              _buildSuggestionChip("Tips for better sleep"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () {
        _messageController.text = text;
        _sendMessage();
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(children: [
        SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Theme.of(context).colorScheme.primary)),
        const SizedBox(width: 12),
        Text("Axon Ally is thinking...",
            style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type your message here...',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none),
                filled: true,
                fillColor:
                    Theme.of(context).colorScheme.secondary.withOpacity(0.5),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                suffixIcon: IconButton(
                    icon: const Icon(Icons.mic_none), onPressed: () {}),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
            iconSize: 24,
            padding: const EdgeInsets.all(16),
            style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white),
          ),
        ]),
      ),
    );
  }
}
