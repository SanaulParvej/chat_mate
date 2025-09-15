import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_user.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../constants/app_constants.dart';

/// Firestore service to handle all database operations
class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const Uuid _uuid = Uuid();

  // Users Collection Operations

  /// Create a new user document in Firestore
  Future<void> createUser(ChatUser user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toMap());

      if (kDebugMode) {
        print('User created successfully: ${user.uid}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating user: $e');
      }
      throw 'Failed to create user profile';
    }
  }

  /// Get user by ID
  Future<ChatUser?> getUser(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return ChatUser.fromDocument(doc);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user: $e');
      }
      throw 'Failed to get user data';
    }
  }

  /// Update user profile
  Future<void> updateUser(ChatUser user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update(user.toMap());

      if (kDebugMode) {
        print('User updated successfully: ${user.uid}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating user: $e');
      }
      throw 'Failed to update user profile';
    }
  }

  /// Update user online status and last seen
  Future<void> updateUserOnlineStatus(String userId,
      {required bool isOnline}) async {
    try {
      final updateData = {
        'isOnline': isOnline,
        'lastSeen': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(updateData);

      if (kDebugMode) {
        print('User online status updated: $userId - $isOnline');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating online status: $e');
      }
      // Don't throw error for online status updates to avoid disrupting user experience
    }
  }

  /// Get all users except current user
  Future<List<ChatUser>> getAllUsers(String currentUserId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where(FieldPath.documentId, isNotEqualTo: currentUserId)
          .get();

      return querySnapshot.docs
          .map((doc) => ChatUser.fromDocument(doc))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting all users: $e');
      }
      throw 'Failed to load users';
    }
  }

  /// Search users by name or email
  Future<List<ChatUser>> searchUsers(String query, String currentUserId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where(FieldPath.documentId, isNotEqualTo: currentUserId)
          .get();

      final users = querySnapshot.docs
          .map((doc) => ChatUser.fromDocument(doc))
          .where((user) =>
              user.name.toLowerCase().contains(query.toLowerCase()) ||
              user.email.toLowerCase().contains(query.toLowerCase()))
          .toList();

      return users;
    } catch (e) {
      if (kDebugMode) {
        print('Error searching users: $e');
      }
      throw 'Failed to search users';
    }
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .delete();

      if (kDebugMode) {
        print('User deleted successfully: $userId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting user: $e');
      }
      throw 'Failed to delete user';
    }
  }

  // Chat Collection Operations

  /// Create or get existing chat between two users
  Future<String> createOrGetChat(String userId1, String userId2) async {
    try {
      // Check if chat already exists
      final existingChat = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('participantIds', arrayContains: userId1)
          .get();

      for (var doc in existingChat.docs) {
        final chat = Chat.fromDocument(doc);
        if (chat.participantIds.contains(userId2)) {
          return chat.id;
        }
      }

      // Create new chat if doesn't exist
      final user1 = await getUser(userId1);
      final user2 = await getUser(userId2);

      if (user1 == null || user2 == null) {
        throw 'Failed to get user information';
      }

      final chatId = _uuid.v4();
      final chat = Chat(
        id: chatId,
        participantIds: [userId1, userId2],
        participantNames: [user1.name, user2.name],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .set(chat.toMap());

      if (kDebugMode) {
        print('Chat created successfully: $chatId');
      }

      return chatId;
    } catch (e) {
      if (kDebugMode) {
        print('Error creating/getting chat: $e');
      }
      throw 'Failed to create chat';
    }
  }

  /// Get user's chats
  Stream<List<Chat>> getUserChats(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('participantIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final chats = snapshot.docs.map((doc) => Chat.fromDocument(doc)).toList();
      // Sort locally to avoid need for composite index
      chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return chats;
    });
  }

  /// Update chat's last message
  Future<void> updateChatLastMessage(String chatId, Message message) async {
    try {
      final updateData = {
        'lastMessage': message.content,
        'lastMessageTime': message.timestamp.toIso8601String(),
        'lastMessageSenderId': message.senderId,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update(updateData);

      if (kDebugMode) {
        print('Chat last message updated: $chatId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating chat last message: $e');
      }
      // Don't throw error to avoid disrupting message sending
    }
  }

  /// Update typing status
  Future<void> updateTypingStatus(
      String chatId, String userId, bool isTyping) async {
    try {
      final updateData = {
        'isTyping': isTyping,
        'typingUserId': isTyping ? userId : null,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update(updateData);
    } catch (e) {
      if (kDebugMode) {
        print('Error updating typing status: $e');
      }
      // Don't throw error for typing status updates
    }
  }

  // Message Collection Operations

  /// Send a new message
  Future<void> sendMessage(Message message) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(message.chatId)
          .collection(AppConstants.messagesCollection)
          .doc(message.id)
          .set(message.toMap());

      // Update chat's last message
      await updateChatLastMessage(message.chatId, message);

      if (kDebugMode) {
        print('Message sent successfully: ${message.id}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending message: $e');
      }
      throw 'Failed to send message';
    }
  }

  /// Get messages for a chat
  Stream<List<Message>> getChatMessages(String chatId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesCollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Message.fromDocument(doc)).toList());
  }

  /// Mark message as read
  Future<void> markMessageAsRead(String chatId, String messageId) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .update({'isRead': true});

      if (kDebugMode) {
        print('Message marked as read: $messageId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error marking message as read: $e');
      }
      // Don't throw error for read status updates
    }
  }

  /// Mark all messages in chat as read for a user
  Future<void> markAllMessagesAsRead(String chatId, String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();

      if (kDebugMode) {
        print('All messages marked as read for chat: $chatId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error marking all messages as read: $e');
      }
      // Don't throw error for read status updates
    }
  }

  /// Delete a message
  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .delete();

      if (kDebugMode) {
        print('Message deleted successfully: $messageId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting message: $e');
      }
      throw 'Failed to delete message';
    }
  }

  /// Get unread message count for a chat
  Future<int> getUnreadMessageCount(String chatId, String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting unread message count: $e');
      }
      return 0;
    }
  }
}
