import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/loading_widget.dart';
import '../widgets/custom_button.dart';
import '../utils/ui_utils.dart';

/// Individual chat screen for real-time messaging
class ChatScreen extends StatefulWidget {
  final String chatId;

  const ChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();
  bool _isTyping = false;

  // Store provider references to avoid accessing context in dispose
  ChatProvider? _chatProvider;
  AuthProvider? _authProvider;

  @override
  void initState() {
    super.initState();
    _initializeChat();
    _messageFocusNode.addListener(_onFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Save provider references safely
    _chatProvider = Provider.of<ChatProvider>(context, listen: false);
    _authProvider = Provider.of<AuthProvider>(context, listen: false);
  }

  @override
  void dispose() {
    _stopTypingSafely();
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  void _initializeChat() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      chatProvider.openChat(widget.chatId);

      // Mark all messages as read when opening chat
      if (authProvider.currentUserId != null) {
        chatProvider.markAllMessagesAsRead(authProvider.currentUserId!);
      }
    });
  }

  void _onFocusChange() {
    if (_messageFocusNode.hasFocus) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? AppConstants.darkBackgroundColor
          : AppConstants.backgroundColor,
      appBar: _buildAppBar(isDarkMode),
      body: Consumer2<AuthProvider, ChatProvider>(
        builder: (context, authProvider, chatProvider, child) {
          return Column(
            children: [
              Expanded(
                child: _buildMessagesList(authProvider, chatProvider),
              ),
              _buildTypingIndicator(chatProvider),
              _buildMessageInput(authProvider, chatProvider, isDarkMode),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDarkMode) {
    return AppBar(
      backgroundColor: isDarkMode
          ? AppConstants.darkSurfaceColor
          : AppConstants.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () {
          _stopTypingSafely();
          Navigator.of(context).pop();
        },
        icon: const Icon(Icons.arrow_back),
      ),
      title: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          final chat = chatProvider.getChatById(widget.chatId);
          final authProvider =
              Provider.of<AuthProvider>(context, listen: false);

          if (chat == null || authProvider.currentUserId == null) {
            return const Text('Chat');
          }

          final otherParticipantName =
              chat.getOtherParticipantName(authProvider.currentUserId!);
          final otherParticipantId =
              chat.getOtherParticipantId(authProvider.currentUserId!);
          final otherUser = chatProvider.getUserById(otherParticipantId ?? '');

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                otherParticipantName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (otherUser != null)
                Text(
                  otherUser.isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
            ],
          );
        },
      ),
      actions: [
        PopupMenuButton<String>(
          onSelected: _handleMenuSelection,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'info',
              child: Row(
                children: [
                  Icon(Icons.info),
                  SizedBox(width: 12),
                  Text('Chat Info'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.clear_all),
                  SizedBox(width: 12),
                  Text('Clear Chat'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessagesList(
      AuthProvider authProvider, ChatProvider chatProvider) {
    if (chatProvider.currentChatMessages.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: chatProvider.currentChatMessages.length,
      itemBuilder: (context, index) {
        final message = chatProvider.currentChatMessages[index];
        final isCurrentUser = message.senderId == authProvider.currentUserId;

        return ChatBubble(
          message: message,
          isCurrentUser: isCurrentUser,
          onLongPress: () => _showMessageOptions(message),
          onImageTap: () => _showImageFullScreen(message.imageUrl!),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.message_outlined,
            size: 60,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No messages yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start the conversation!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(ChatProvider chatProvider) {
    if (!chatProvider.isTyping || chatProvider.typingUserId == null) {
      return const SizedBox.shrink();
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (chatProvider.typingUserId == authProvider.currentUserId) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const SizedBox(width: 50), // Space for avatar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(3, (index) {
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 400 + (index * 200)),
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[600],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'typing...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(
      AuthProvider authProvider, ChatProvider chatProvider, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppConstants.darkSurfaceColor : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDarkMode ? Colors.grey[800]! : Colors.grey[200]!,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            CustomIconButton(
              icon: Icons.image,
              onPressed: () => _pickImage(authProvider, chatProvider),
              color: AppConstants.primaryColor,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _messageController,
                focusNode: _messageFocusNode,
                maxLines: null,
                textInputAction: TextInputAction.send,
                style: TextStyle(
                  color: isDarkMode
                      ? AppConstants.textColorDark
                      : AppConstants.textColorPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(
                    color: isDarkMode
                        ? AppConstants.textColorDark.withValues(alpha: 0.6)
                        : AppConstants.textColorSecondary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDarkMode
                      ? AppConstants.darkBackgroundColor
                      : Colors.grey[100],
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onChanged: (text) {
                  if (text.isNotEmpty && !_isTyping) {
                    _startTyping(authProvider, chatProvider);
                  } else if (text.isEmpty && _isTyping) {
                    _stopTyping();
                  }
                },
                onSubmitted: (text) {
                  if (text.trim().isNotEmpty) {
                    _sendMessage(authProvider, chatProvider);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            CustomIconButton(
              icon: Icons.send,
              onPressed: () {
                if (_messageController.text.trim().isNotEmpty) {
                  _sendMessage(authProvider, chatProvider);
                }
              },
              color: Colors.white,
              backgroundColor: AppConstants.primaryColor,
              size: 40,
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'info':
        UIUtils.showSnackBar(context, 'Chat info coming soon!');
        break;
      case 'clear':
        _confirmClearChat();
        break;
    }
  }

  void _confirmClearChat() {
    UIUtils.showConfirmationDialog(
      context,
      title: 'Clear Chat',
      message: 'Are you sure you want to clear all messages?',
      confirmText: 'Clear',
    ).then((confirmed) {
      if (confirmed) {
        UIUtils.showSnackBar(context, 'Clear chat coming soon!');
      }
    });
  }

  void _showMessageOptions(dynamic message) {
    UIUtils.showCustomBottomSheet(
      context,
      Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy Message'),
              onTap: () {
                Navigator.of(context).pop();
                // Implement copy message
                UIUtils.showSnackBar(context, 'Message copied!');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Message'),
              onTap: () {
                Navigator.of(context).pop();
                _confirmDeleteMessage(message);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteMessage(dynamic message) {
    UIUtils.showConfirmationDialog(
      context,
      title: 'Delete Message',
      message: 'Are you sure you want to delete this message?',
      confirmText: 'Delete',
    ).then((confirmed) {
      if (confirmed) {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        chatProvider.deleteMessage(widget.chatId, message.id);
      }
    });
  }

  void _showImageFullScreen(String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(imageUrl),
            ),
          ),
        ),
      ),
    );
  }

  void _startTyping(AuthProvider authProvider, ChatProvider chatProvider) {
    if (authProvider.currentUserId != null) {
      _isTyping = true;
      chatProvider.startTyping(widget.chatId, authProvider.currentUserId!);
    }
  }

  void _stopTyping() {
    if (_isTyping) {
      _isTyping = false;
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (authProvider.currentUserId != null) {
        chatProvider.stopTyping(widget.chatId, authProvider.currentUserId!);
      }
    }
  }

  // Safe version for dispose method
  void _stopTypingSafely() {
    if (_isTyping && _chatProvider != null && _authProvider != null) {
      _isTyping = false;
      if (_authProvider!.currentUserId != null) {
        _chatProvider!.stopTyping(widget.chatId, _authProvider!.currentUserId!);
      }
    }
  }

  void _sendMessage(AuthProvider authProvider, ChatProvider chatProvider) {
    final text = _messageController.text.trim();
    if (text.isEmpty || authProvider.currentUser == null) return;

    chatProvider.sendMessage(
      chatId: widget.chatId,
      senderId: authProvider.currentUser!.uid,
      senderName: authProvider.currentUser!.name,
      content: text,
    );

    _messageController.clear();
    _stopTyping();
    _scrollToBottom();
  }

  void _pickImage(AuthProvider authProvider, ChatProvider chatProvider) async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      try {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: source);

        if (pickedFile != null && authProvider.currentUser != null) {
          final imageFile = File(pickedFile.path);

          final success = await chatProvider.sendImageMessage(
            chatId: widget.chatId,
            senderId: authProvider.currentUser!.uid,
            senderName: authProvider.currentUser!.name,
            imageFile: imageFile,
          );

          if (success) {
            _scrollToBottom();
          } else {
            UIUtils.showSnackBar(context, 'Failed to send image',
                isError: true);
          }
        }
      } catch (e) {
        UIUtils.showSnackBar(context, 'Failed to pick image', isError: true);
      }
    }
  }
}
