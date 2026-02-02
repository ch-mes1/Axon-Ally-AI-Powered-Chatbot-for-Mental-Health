import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:axon_ally_frontend/models/chat_message.dart';
import 'package:axon_ally_frontend/models/conversation.dart'; // We need to import the new Conversation model

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // A helper to get the current user, which we'll use a lot
  User? get currentUser => _auth.currentUser;

  // ========================================================
  // NEW CONVERSATION-FOCUSED LOGIC
  // ========================================================

  /// Returns a stream of all conversations for the current user, ordered by the most recently updated.
  Stream<List<Conversation>> getConversations() {
    final user = currentUser;
    if (user == null) return Stream.value([]); // Return empty stream if no user

    return _firestore
        .collection('users') // We now have a top-level 'users' collection
        .doc(user.uid)
        .collection('conversations')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Conversation.fromFirestore(doc))
            .toList());
  }

  /// Creates a new conversation document in Firestore using the first message as the title.
  /// Returns the unique ID of the newly created conversation.
  Future<String> createNewConversation(String firstMessage) async {
    final user = currentUser;
    if (user == null)
      throw Exception("User must be logged in to create a conversation.");

    // Create a new document reference to get a unique ID before writing data
    final newConversationRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('conversations')
        .doc();

    // Create a title from the first message, truncating if it's too long
    final title = firstMessage.length > 35
        ? '${firstMessage.substring(0, 32)}...'
        : firstMessage;

    final newConversation = Conversation(
      id: newConversationRef.id,
      title: title,
      lastMessage: firstMessage,
      timestamp: DateTime.now(),
    );

    // Set the data for the new conversation document
    await newConversationRef.set(newConversation.toMap());
    return newConversationRef.id;
  }

  // ========================================================
  // UPDATED MESSAGE-FOCUSED LOGIC
  // ========================================================

  /// Returns a stream of all messages for a SPECIFIC conversation ID.
  Stream<List<ChatMessage>> getMessages(String conversationId) {
    final user = currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromFirestore(doc))
            .toList());
  }

  /// Adds a new message to a SPECIFIC conversation and updates the conversation's
  /// 'lastMessage' and 'timestamp' fields.
  Future<void> sendMessage(String conversationId, String text,
      {required bool isUser}) async {
    final user = currentUser;
    if (user == null) return;

    final message = ChatMessage(
        text: text,
        isUser: isUser,
        timestamp:
            DateTime.now(), // This will be converted to a server timestamp
        uid: user.uid);

    // Reference to the 'messages' sub-collection within a specific conversation
    final messageCollectionRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('conversations')
        .doc(conversationId)
        .collection('messages');
    await messageCollectionRef.add(message.toMap());

    // Also update the parent conversation document so the list on the profile screen updates
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('conversations')
        .doc(conversationId)
        .update({
      'lastMessage': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Gets the last N messages from a specific conversation to use as context for the AI.
  Future<List<ChatMessage>> getRecentMessages(String conversationId) async {
    final user = currentUser;
    if (user == null) return [];

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(10) // Get the last 10 messages for context
        .get();

    // Reverse to get chronological order (oldest to newest) for the AI model
    return snapshot.docs
        .map((doc) => ChatMessage.fromFirestore(doc))
        .toList()
        .reversed
        .toList();
  }
}
