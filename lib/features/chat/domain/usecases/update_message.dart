import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';

class UpdateMessage extends UseCase<void, UpdateMessageParams> {
  final ChatRepository repository;

  UpdateMessage(this.repository);

  @override
  Future<Either<Failure, void>> call(UpdateMessageParams params) async {
    return await repository.updateMessage(
      messageId: params.messageId,
      senderId: params.senderId,
      receiverId: params.receiverId,
      newMessage: params.newMessage,
    );
  }
}

class UpdateMessageParams {
  final String messageId;
  final String senderId;
  final String receiverId;
  final String newMessage;

  UpdateMessageParams({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    required this.newMessage,
  });
}