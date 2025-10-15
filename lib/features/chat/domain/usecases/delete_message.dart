import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';

class DeleteMessage extends UseCase<void, DeleteMessageParams> {
  final ChatRepository repository;

  DeleteMessage(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteMessageParams params) async {
    return await repository.deleteMessage(
      messageId: params.messageId,
      senderId: params.senderId,
      receiverId: params.receiverId,
    );
  }
}

class DeleteMessageParams {
  final String messageId;
  final String senderId;
  final String receiverId;

  DeleteMessageParams({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
  });
}