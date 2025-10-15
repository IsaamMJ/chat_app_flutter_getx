import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignUp extends UseCase<UserEntity, SignUpParams> {
  final AuthRepository repository;

  SignUp(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams params) async {
    return await repository.signUp(
      name: params.name,
      email: params.email,
      password: params.password,
      mobileNumber: params.mobileNumber,
    );
  }
}

class SignUpParams {
  final String name;
  final String email;
  final String password;
  final String mobileNumber;

  SignUpParams({
    required this.name,
    required this.email,
    required this.password,
    required this.mobileNumber,
  });
}