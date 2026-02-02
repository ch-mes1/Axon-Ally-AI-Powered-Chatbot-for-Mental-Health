// --- FIX: Import the core firebase library to get access to the 'Timestamp' class ---
import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final String title;
  final String lastMessage;
  final DateTime timestamp;

  Conversation({
    required this.id,
    required this.title,
    required this.lastMessage,
    required this.timestamp,
  });

  /// Converts this Conversation object into a Map that can be stored in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'lastMessage': lastMessage,
      // The Timestamp class is now correctly recognized.
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Creates a Conversation object from a Firestore document snapshot.
  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    // Cast the document's data to a Map.
    final data = doc.data() as Map<String, dynamic>;

    return Conversation(
      // The document's ID is part of the snapshot, not the data map.
      id: doc.id,

      // Use null-aware operators (??) to provide default fallback values.
      title: data['title'] ?? 'Untitled Chat',
      lastMessage: data['lastMessage'] ?? '',

      // --- FIX: Safely cast the timestamp ---
      // 1. Cast the field to a nullable 'Timestamp?'
      // 2. If it's null, use Timestamp.now() as a fallback.
      // 3. Then, convert the final Timestamp object to a DateTime.
      timestamp: (data['timestamp'] as Timestamp? ?? Timestamp.now()).toDate(),
    );
  }
}
