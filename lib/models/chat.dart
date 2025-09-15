import 'package:cloud_firestore/cloud_firestore.dart';

/// Chat model representing a conversation between users
class Chat {
  final String id;
  final List<String> participantIds;
  final List<String> participantNames;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCounts; // userId -> unread count
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isTyping;
  final String? typingUserId;

  Chat({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSenderId,
    this.unreadCounts = const {},
    required this.createdAt,
    required this.updatedAt,
    this.isTyping = false,
    this.typingUserId,
  });

  /// Convert Chat to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participantIds': participantIds,
      'participantNames': participantNames,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCounts': unreadCounts,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isTyping': isTyping,
      'typingUserId': typingUserId,
    };
  }

  /// Create Chat from Firestore document
  factory Chat.fromMap(Map<String, dynamic> map) {
    return Chat(
      id: map['id'] ?? '',
      participantIds: List<String>.from(map['participantIds'] ?? []),
      participantNames: List<String>.from(map['participantNames'] ?? []),
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.parse(map['lastMessageTime'])
          : null,
      lastMessageSenderId: map['lastMessageSenderId'],
      unreadCounts: Map<String, int>.from(map['unreadCounts'] ?? {}),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isTyping: map['isTyping'] ?? false,
      typingUserId: map['typingUserId'],
    );
  }

  /// Create Chat from Firestore DocumentSnapshot
  factory Chat.fromDocument(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    data['id'] = doc.id;
    return Chat.fromMap(data);
  }

  /// Get the other participant's name (for one-on-one chats)
  String getOtherParticipantName(String currentUserId) {
    final currentUserIndex = participantIds.indexOf(currentUserId);
    if (currentUserIndex == -1 || participantNames.length < 2) {
      return 'Unknown User';
    }

    // Return the other participant's name
    final otherIndex = currentUserIndex == 0 ? 1 : 0;
    return participantNames.length > otherIndex
        ? participantNames[otherIndex]
        : 'Unknown User';
  }

  /// Get the other participant's ID (for one-on-one chats)
  String? getOtherParticipantId(String currentUserId) {
    for (String id in participantIds) {
      if (id != currentUserId) {
        return id;
      }
    }
    return null;
  }

  /// Get unread count for a specific user
  int getUnreadCount(String userId) {
    return unreadCounts[userId] ?? 0;
  }

  /// Check if the current user has unread messages
  bool hasUnreadMessages(String userId) {
    return getUnreadCount(userId) > 0;
  }

  /// Create a copy of Chat with updated fields
  Chat copyWith({
    String? id,
    List<String>? participantIds,
    List<String>? participantNames,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    Map<String, int>? unreadCounts,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isTyping,
    String? typingUserId,
  }) {
    return Chat(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isTyping: isTyping ?? this.isTyping,
      typingUserId: typingUserId ?? this.typingUserId,
    );
  }

  @override
  String toString() {
    return 'Chat(id: $id, participants: $participantNames, lastMessage: $lastMessage)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Chat && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
