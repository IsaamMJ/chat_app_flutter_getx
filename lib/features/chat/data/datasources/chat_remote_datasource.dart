import 'package:firebase_database/firebase_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../../auth/data/models/user_model.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<UserModel>> getAllUsers(String currentUserId);

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  });

  Stream<List<MessageModel>> getMessages({
    required String userId1,
    required String userId2,
  });

  Future<void> updateMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
    required String newMessage,
  });

  Future<void> deleteMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
  });

  Future<void> markAsRead({
    required String messageId,
    required String senderId,
    required String receiverId,
  });
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseDatabase database;

  ChatRemoteDataSourceImpl({required this.database});

  // Helper method to generate consistent chat ID
  String _getChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  @override
  Future<List<UserModel>> getAllUsers(String currentUserId) async {
    try {
      print('👥 Fetching all users except: $currentUserId');

      final snapshot = await database.ref('users').get();

      if (!snapshot.exists) {
        print('⚠️ No users found in database');
        return [];
      }

      final users = <UserModel>[];
      final children = snapshot.children;

      for (var child in children) {
        // Skip current user
        if (child.key != currentUserId) {
          users.add(UserModel.fromSnapshot(child));
        }
      }

      print('✅ Found ${users.length} users');
      return users;
    } catch (e) {
      print('❌ Error fetching users: $e');
      throw ServerException('Failed to fetch users: $e');
    }
  }

  @override
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    try {
      print('💬 Sending message from $senderId to $receiverId');

      final chatId = _getChatId(senderId, receiverId);
      final messageRef = database.ref('messages/$chatId').push();

      final messageModel = MessageModel(
        id: messageRef.key!,
        senderId: senderId,
        receiverId: receiverId,
        message: message,
        timestamp: DateTime.now(),
        isRead: false,
      );

      await messageRef.set(messageModel.toJson());

      print('✅ Message sent successfully with ID: ${messageRef.key}');
    } catch (e) {
      print('❌ Error sending message: $e');
      throw ServerException('Failed to send message: $e');
    }
  }

  @override
  Stream<List<MessageModel>> getMessages({
    required String userId1,
    required String userId2,
  }) {
    try {
      print('📖 Listening to messages between $userId1 and $userId2');

      final chatId = _getChatId(userId1, userId2);
      final messagesRef = database.ref('messages/$chatId');

      return messagesRef
          .orderByChild('timestamp')
          .onValue
          .map((event) {
        final snapshot = event.snapshot;

        if (!snapshot.exists) {
          print('ℹ️ No messages found for chat: $chatId');
          return <MessageModel>[];
        }

        final messages = <MessageModel>[];
        final children = snapshot.children;

        for (var child in children) {
          messages.add(MessageModel.fromSnapshot(child));
        }

        // Sort by timestamp (oldest first)
        messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

        print('📬 Loaded ${messages.length} messages');
        return messages;
      });
    } catch (e) {
      print('❌ Error getting messages stream: $e');
      throw ServerException('Failed to get messages: $e');
    }
  }

  @override
  Future<void> updateMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
    required String newMessage,
  }) async {
    try {
      print('✏️ Updating message $messageId');

      final chatId = _getChatId(senderId, receiverId);
      final messageRef = database.ref('messages/$chatId/$messageId');

      // Check if message exists
      final snapshot = await messageRef.get();
      if (!snapshot.exists) {
        throw ServerException('Message not found');
      }

      // Only sender can update their own message
      final data = snapshot.value as Map<dynamic, dynamic>;
      if (data['senderId'] != senderId) {
        throw ServerException('You can only update your own messages');
      }

      await messageRef.update({
        'message': newMessage,
      });

      print('✅ Message updated successfully');
    } catch (e) {
      print('❌ Error updating message: $e');
      throw ServerException('Failed to update message: $e');
    }
  }

  @override
  Future<void> deleteMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
  }) async {
    try {
      print('🗑️ Deleting message $messageId');

      final chatId = _getChatId(senderId, receiverId);
      final messageRef = database.ref('messages/$chatId/$messageId');

      // Check if message exists
      final snapshot = await messageRef.get();
      if (!snapshot.exists) {
        throw ServerException('Message not found');
      }

      // Only sender can delete their own message
      final data = snapshot.value as Map<dynamic, dynamic>;
      if (data['senderId'] != senderId) {
        throw ServerException('You can only delete your own messages');
      }

      await messageRef.remove();

      print('✅ Message deleted successfully');
    } catch (e) {
      print('❌ Error deleting message: $e');
      throw ServerException('Failed to delete message: $e');
    }
  }

  @override
  Future<void> markAsRead({
    required String messageId,
    required String senderId,
    required String receiverId,
  }) async {
    try {
      print('👁️ Marking message $messageId as read');

      final chatId = _getChatId(senderId, receiverId);
      final messageRef = database.ref('messages/$chatId/$messageId');

      await messageRef.update({
        'isRead': true,
      });

      print('✅ Message marked as read');
    } catch (e) {
      print('❌ Error marking message as read: $e');
      throw ServerException('Failed to mark message as read: $e');
    }
  }
}