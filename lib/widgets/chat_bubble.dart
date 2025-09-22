import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/message.dart';
import '../constants/app_constants.dart';

/// Chat bubble widget for displaying messages
class ChatBubble extends StatelessWidget {
  final Message message;
  final bool isCurrentUser;
  final VoidCallback? onLongPress;
  final VoidCallback? onImageTap;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.onLongPress,
    this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment:
            isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isCurrentUser) _buildAvatar(),
          Flexible(
            child: GestureDetector(
              onLongPress: onLongPress,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                margin: EdgeInsets.only(
                  left: isCurrentUser ? 40 : 8,
                  right: isCurrentUser ? 8 : 40,
                ),
                decoration: BoxDecoration(
                  color: _getBubbleColor(isDarkMode),
                  borderRadius: _getBorderRadius(),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMessageContent(context, isDarkMode),
                    _buildMessageInfo(isDarkMode),
                  ],
                ),
              ),
            ),
          ),
          if (isCurrentUser) _buildAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppConstants.primaryColor
            : AppConstants.accentColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          message.senderName.isNotEmpty
              ? message.senderName[0].toUpperCase()
              : 'U',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, bool isDarkMode) {
    if (message.type == MessageType.image && message.imageUrl != null) {
      return _buildImageMessage(context);
    } else {
      return _buildTextMessage(isDarkMode);
    }
  }

  Widget _buildTextMessage(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        message.content,
        style: TextStyle(
          color: _getTextColor(isDarkMode),
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildImageMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: GestureDetector(
        onTap: onImageTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: message.imageUrl!,
            width: 200,
            height: 200,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              child: const Icon(
                Icons.error,
                color: Colors.red,
                size: 40,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInfo(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timeago.format(message.timestamp),
            style: TextStyle(
              color: _getTimeColor(isDarkMode),
              fontSize: 12,
            ),
          ),
          if (isCurrentUser) ...[
            const SizedBox(width: 4),
            Icon(
              message.isRead ? Icons.done_all : Icons.done,
              color: message.isRead
                  ? AppConstants.accentColor
                  : _getTimeColor(isDarkMode),
              size: 16,
            ),
          ],
        ],
      ),
    );
  }

  Color _getBubbleColor(bool isDarkMode) {
    if (isCurrentUser) {
      return isDarkMode
          ? AppConstants.primaryColor.withValues(alpha: 0.8)
          : AppConstants.chatBubbleSent; // WhatsApp sent message color
    } else {
      return isDarkMode
          ? AppConstants.chatBubbleOtherDark
          : AppConstants.chatBubbleOther; // WhatsApp received message color
    }
  }

  Color _getTextColor(bool isDarkMode) {
    if (isCurrentUser) {
      return isDarkMode ? Colors.white : AppConstants.textColorPrimary;
    } else {
      return isDarkMode
          ? AppConstants.textColorDark
          : AppConstants.textColorPrimary;
    }
  }

  Color _getTimeColor(bool isDarkMode) {
    if (isCurrentUser) {
      return isDarkMode ? Colors.white70 : AppConstants.textColorSecondary;
    } else {
      return isDarkMode
          ? AppConstants.textColorDark.withValues(alpha: 0.7)
          : AppConstants.textColorSecondary;
    }
  }

  BorderRadius _getBorderRadius() {
    if (isCurrentUser) {
      return const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(4),
      );
    } else {
      return const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomLeft: Radius.circular(4),
        bottomRight: Radius.circular(20),
      );
    }
  }
}
