import 'package:cloud_firestore/cloud_firestore.dart';

/// A data model class that represents a single message in the chat.
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String uid; // The user ID of the person who sent the message

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    required this.uid,
  });

  /// Converts this ChatMessage object into a Map<String, dynamic>.
  /// This is the format required for writing data to Firestore.
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'role': isUser ? 'user' : 'assistant',
      // Firestore works best with its own Timestamp object
      'timestamp': Timestamp.fromDate(timestamp),
      'uid': uid,
    };
  }

  /// A factory constructor to create a ChatMessage object from a Firestore document.
  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    // Cast the document data to a Map to access its fields.
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return ChatMessage(
      // Use null-aware operators (??) to provide default values
      // if the data from Firestore is missing or malformed.
      text: data['text'] ?? '',
      isUser: data['role'] == 'user',
      timestamp: (data['timestamp'] as Timestamp? ?? Timestamp.now()).toDate(),
      uid: data['uid'] ?? '',
    );
  }
}
