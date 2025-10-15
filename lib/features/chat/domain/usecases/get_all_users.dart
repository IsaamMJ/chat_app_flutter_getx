import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../repositories/chat_repository.dart';

class GetAllUsers extends UseCase<List<UserEntity>, String> {
  final ChatRepository repository;

  GetAllUsers(this.repository);

  @override
  Future<Either<Failure, List<UserEntity>>> call(String currentUserId) async {
    return await repository.getAllUsers(currentUserId);
  }
}