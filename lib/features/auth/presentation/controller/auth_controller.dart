import 'package:get/get.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_up.dart';
import '../../domain/usecases/sign_out.dart';
import '../../../../core/usecases/usecase.dart';

class AuthController extends GetxController {
  final SignIn signInUseCase;
  final SignUp signUpUseCase;
  final SignOut signOutUseCase;

  AuthController({
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.signOutUseCase,
  });

  // Observable variables - GetX will rebuild UI when these change
  final Rx<UserEntity?> _currentUser = Rx<UserEntity?>(null);
  UserEntity? get currentUser => _currentUser.value;

  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  final RxString _errorMessage = ''.obs;
  String get errorMessage => _errorMessage.value;

  // Check if user is authenticated
  bool get isAuthenticated => _currentUser.value != null;

  // Sign In Method
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading.value = true;
    _errorMessage.value = '';

    final params = SignInParams(email: email, password: password);
    final result = await signInUseCase(params);

    result.fold(
          (failure) {
        // Left side = error
        _errorMessage.value = failure.message;
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (user) {
        // Right side = success
        _currentUser.value = user;
        Get.snackbar(
          'Success',
          'Welcome back, ${user.name}!',
          snackPosition: SnackPosition.BOTTOM,
        );
        // Navigate to home page
        Get.offAllNamed('/home');
      },
    );

    _isLoading.value = false;
  }

  // Sign Up Method
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String mobileNumber,
  }) async {
    _isLoading.value = true;
    _errorMessage.value = '';

    final params = SignUpParams(
      name: name,
      email: email,
      password: password,
      mobileNumber: mobileNumber,
    );

    final result = await signUpUseCase(params);

    result.fold(
          (failure) {
        _errorMessage.value = failure.message;
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (user) {
        _currentUser.value = user;
        Get.snackbar(
          'Success',
          'Account created successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.offAllNamed('/home');
      },
    );

    _isLoading.value = false;
  }

  // Sign Out Method
  Future<void> signOut() async {
    _isLoading.value = true;

    final result = await signOutUseCase(NoParams());

    result.fold(
          (failure) {
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (_) {
        _currentUser.value = null;
        Get.snackbar(
          'Success',
          'Signed out successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.offAllNamed('/login');
      },
    );

    _isLoading.value = false;
  }

  void clearError() {
    _errorMessage.value = '';
  }
}