import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<UserEntity>>> getAllUsers(
      String currentUserId) async {
    try {
      final users = await remoteDataSource.getAllUsers(currentUserId);
      return Right(users);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    try {
      await remoteDataSource.sendMessage(
        senderId: senderId,
        receiverId: receiverId,
        message: message,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages({
    required String userId1,
    required String userId2,
  }) {
    try {
      return remoteDataSource
          .getMessages(
        userId1: userId1,
        userId2: userId2,
      )
          .map((messages) => Right<Failure, List<MessageEntity>>(messages))
          .handleError((error) {
        if (error is ServerException) {
          return Left<Failure, List<MessageEntity>>(
              ServerFailure(error.message));
        }
        return Left<Failure, List<MessageEntity>>(
            ServerFailure(error.toString()));
      });
    } catch (e) {
      return Stream.value(Left(ServerFailure(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> updateMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
    required String newMessage,
  }) async {
    try {
      await remoteDataSource.updateMessage(
        messageId: messageId,
        senderId: senderId,
        receiverId: receiverId,
        newMessage: newMessage,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
  }) async {
    try {
      await remoteDataSource.deleteMessage(
        messageId: messageId,
        senderId: senderId,
        receiverId: receiverId,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead({
    required String messageId,
    required String senderId,
    required String receiverId,
  }) async {
    try {
      await remoteDataSource.markAsRead(
        messageId: messageId,
        senderId: senderId,
        receiverId: receiverId,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}