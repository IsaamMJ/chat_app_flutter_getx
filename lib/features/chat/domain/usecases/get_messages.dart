import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class GetMessages {
  final ChatRepository repository;

  GetMessages(this.repository);

  // Note: This returns a Stream, not Future
  Stream<Either<Failure, List<MessageEntity>>> call(GetMessagesParams params) {
    return repository.getMessages(
      userId1: params.userId1,
      userId2: params.userId2,
    );
  }
}

class GetMessagesParams {
  final String userId1;
  final String userId2;

  GetMessagesParams({
    required this.userId1,
    required this.userId2,
  });
}