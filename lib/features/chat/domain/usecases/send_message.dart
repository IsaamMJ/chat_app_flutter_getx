import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';

class SendMessage extends UseCase<void, SendMessageParams> {
  final ChatRepository repository;

  SendMessage(this.repository);

  @override
  Future<Either<Failure, void>> call(SendMessageParams params) async {
    return await repository.sendMessage(
      senderId: params.senderId,
      receiverId: params.receiverId,
      message: params.message,
    );
  }
}

class SendMessageParams {
  final String senderId;
  final String receiverId;
  final String message;

  SendMessageParams({
    required this.senderId,
    required this.receiverId,
    required this.message,
  });
}