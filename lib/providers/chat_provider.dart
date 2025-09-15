import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../models/chat_user.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Chat state management using Provider
class ChatProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  static const Uuid _uuid = Uuid();

  List<Chat> _chats = [];
  List<Message> _currentChatMessages = [];
  List<ChatUser> _users = [];
  String? _currentChatId;
  bool _isLoading = false;
  String? _error;
  bool _isTyping = false;
  String? _typingUserId;
  Timer? _typingTimer;

  // Stream subscriptions
  StreamSubscription<List<Chat>>? _chatsSubscription;
  StreamSubscription<List<Message>>? _messagesSubscription;

  // Getters
  List<Chat> get chats => _chats;
  List<Message> get currentChatMessages => _currentChatMessages;
  List<ChatUser> get users => _users;
  String? get currentChatId => _currentChatId;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isTyping => _isTyping;
  String? get typingUserId => _typingUserId;

  /// Initialize chat provider
  Future<void> initializeChats(String userId) async {
    try {
      if (kDebugMode) {
        print('ChatProvider: Initializing chats for user: $userId');
      }
      _setLoading(true);
      _clearError();

      _loadUserChats(userId);
      await _loadUsers(userId);

      if (kDebugMode) {
        print('ChatProvider: Initialization complete');
      }
    } catch (e) {
      _setError('Failed to initialize chats: $e');
      if (kDebugMode) {
        print('ChatProvider: Initialization failed: $e');
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Load user's chats
  void _loadUserChats(String userId) {
    try {
      if (kDebugMode) {
        print('ChatProvider: Loading chats for user: $userId');
      }

      _chatsSubscription?.cancel();
      _chatsSubscription = _firestoreService.getUserChats(userId).listen(
        (chats) {
          if (kDebugMode) {
            print('ChatProvider: Received ${chats.length} chats');
          }
          _chats = chats;
          notifyListeners();
        },
        onError: (error) {
          _setError('Failed to load chats: $error');
          if (kDebugMode) {
            print('Error loading chats: $error');
          }
        },
      );
    } catch (e) {
      _setError('Failed to initialize chats');
      if (kDebugMode) {
        print('Error initializing chats: $e');
      }
    }
  }

  /// Load all users for starting new chats
  Future<void> _loadUsers(String currentUserId) async {
    try {
      final users = await _firestoreService.getAllUsers(currentUserId);
      _users = users;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load users');
      if (kDebugMode) {
        print('Error loading users: $e');
      }
    }
  }

  /// Search users
  Future<List<ChatUser>> searchUsers(String query, String currentUserId) async {
    try {
      return await _firestoreService.searchUsers(query, currentUserId);
    } catch (e) {
      _setError('Failed to search users');
      if (kDebugMode) {
        print('Error searching users: $e');
      }
      return [];
    }
  }

  /// Start or get existing chat with a user
  Future<String?> startChat(String otherUserId, String currentUserId) async {
    try {
      _setLoading(true);
      _clearError();

      final chatId =
          await _firestoreService.createOrGetChat(currentUserId, otherUserId);

      if (kDebugMode) {
        print('Chat started/retrieved: $chatId');
      }

      return chatId;
    } catch (e) {
      _setError('Failed to start chat');
      if (kDebugMode) {
        print('Error starting chat: $e');
      }
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Open a specific chat and listen to messages
  void openChat(String chatId) {
    try {
      _currentChatId = chatId;
      _currentChatMessages.clear();

      // Cancel previous subscription
      _messagesSubscription?.cancel();

      // Listen to messages for this chat
      _messagesSubscription = _firestoreService.getChatMessages(chatId).listen(
        (messages) {
          _currentChatMessages = messages;
          notifyListeners();
        },
        onError: (error) {
          _setError('Failed to load messages: $error');
          if (kDebugMode) {
            print('Error loading messages: $error');
          }
        },
      );

      if (kDebugMode) {
        print('Opened chat: $chatId');
      }
    } catch (e) {
      _setError('Failed to open chat');
      if (kDebugMode) {
        print('Error opening chat: $e');
      }
    }
  }

  /// Close current chat
  void closeChat() {
    _messagesSubscription?.cancel();
    _currentChatId = null;
    _currentChatMessages.clear();
    _stopTyping();
    notifyListeners();
  }

  /// Send text message
  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String content,
  }) async {
    try {
      _clearError();

      final message = Message(
        id: _uuid.v4(),
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        content: content,
        type: MessageType.text,
        timestamp: DateTime.now(),
      );

      await _firestoreService.sendMessage(message);

      if (kDebugMode) {
        print('Message sent successfully: ${message.id}');
      }

      return true;
    } catch (e) {
      _setError('Failed to send message');
      if (kDebugMode) {
        print('Error sending message: $e');
      }
      return false;
    }
  }

  /// Send image message
  Future<bool> sendImageMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required File imageFile,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      // Upload image first
      final imageUrl = await StorageService.uploadChatImage(imageFile, chatId);

      if (imageUrl != null) {
        final message = Message(
          id: _uuid.v4(),
          chatId: chatId,
          senderId: senderId,
          senderName: senderName,
          content: 'Image',
          type: MessageType.image,
          timestamp: DateTime.now(),
          imageUrl: imageUrl,
        );

        await _firestoreService.sendMessage(message);

        if (kDebugMode) {
          print('Image message sent successfully: ${message.id}');
        }

        return true;
      }

      return false;
    } catch (e) {
      _setError('Failed to send image');
      if (kDebugMode) {
        print('Error sending image: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Mark message as read
  Future<void> markMessageAsRead(String chatId, String messageId) async {
    try {
      await _firestoreService.markMessageAsRead(chatId, messageId);
    } catch (e) {
      if (kDebugMode) {
        print('Error marking message as read: $e');
      }
    }
  }

  /// Mark all messages in current chat as read
  Future<void> markAllMessagesAsRead(String userId) async {
    try {
      if (_currentChatId != null) {
        await _firestoreService.markAllMessagesAsRead(_currentChatId!, userId);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error marking all messages as read: $e');
      }
    }
  }

  /// Start typing indicator
  void startTyping(String chatId, String userId) {
    if (_currentChatId == chatId) {
      _isTyping = true;
      _typingUserId = userId;
      notifyListeners();

      // Update typing status in Firestore
      _firestoreService.updateTypingStatus(chatId, userId, true);

      // Cancel previous timer
      _typingTimer?.cancel();

      // Auto-stop typing after 3 seconds
      _typingTimer = Timer(const Duration(seconds: 3), () {
        stopTyping(chatId, userId);
      });
    }
  }

  /// Stop typing indicator
  void stopTyping(String chatId, String userId) {
    if (_currentChatId == chatId) {
      _isTyping = false;
      _typingUserId = null;
      notifyListeners();

      // Update typing status in Firestore
      _firestoreService.updateTypingStatus(chatId, userId, false);

      _typingTimer?.cancel();
    }
  }

  /// Stop typing without parameters (for internal use)
  void _stopTyping() {
    _isTyping = false;
    _typingUserId = null;
    _typingTimer?.cancel();
  }

  /// Delete a message
  Future<bool> deleteMessage(String chatId, String messageId) async {
    try {
      await _firestoreService.deleteMessage(chatId, messageId);

      if (kDebugMode) {
        print('Message deleted successfully: $messageId');
      }

      return true;
    } catch (e) {
      _setError('Failed to delete message');
      if (kDebugMode) {
        print('Error deleting message: $e');
      }
      return false;
    }
  }

  /// Get unread message count for a chat
  Future<int> getUnreadMessageCount(String chatId, String userId) async {
    try {
      return await _firestoreService.getUnreadMessageCount(chatId, userId);
    } catch (e) {
      if (kDebugMode) {
        print('Error getting unread message count: $e');
      }
      return 0;
    }
  }

  /// Get chat by ID
  Chat? getChatById(String chatId) {
    try {
      return _chats.firstWhere((chat) => chat.id == chatId);
    } catch (e) {
      return null;
    }
  }

  /// Get user by ID
  ChatUser? getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.uid == userId);
    } catch (e) {
      return null;
    }
  }

  /// Refresh chats
  Future<void> refreshChats(String userId) async {
    try {
      _loadUserChats(userId);
      await _loadUsers(userId);
    } catch (e) {
      _setError('Failed to refresh chats');
      if (kDebugMode) {
        print('Error refreshing chats: $e');
      }
    }
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String errorMessage) {
    _error = errorMessage;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear error manually (for UI purposes)
  void clearError() {
    _clearError();
  }

  /// Clean up resources
  @override
  void dispose() {
    _chatsSubscription?.cancel();
    _messagesSubscription?.cancel();
    _typingTimer?.cancel();
    super.dispose();
  }
}
