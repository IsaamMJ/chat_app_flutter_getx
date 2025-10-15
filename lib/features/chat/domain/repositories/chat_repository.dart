import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  // Get all users except current user
  Future<Either<Failure, List<UserEntity>>> getAllUsers(String currentUserId);

  // Send a message
  Future<Either<Failure, void>> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  });

  // Get messages between two users (returns a Stream for real-time updates)
  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required String userId1,
    required String userId2,
  });

  // Update a message
  Future<Either<Failure, void>> updateMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
    required String newMessage,
  });

  // Delete a message
  Future<Either<Failure, void>> deleteMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
  });

  // Mark message as read
  Future<Either<Failure, void>> markAsRead({
    required String messageId,
    required String senderId,
    required String receiverId,
  });
}