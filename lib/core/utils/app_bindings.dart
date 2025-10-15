import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

// Auth imports
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/controller/auth_controller.dart';

// Chat imports
import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/get_all_users.dart';
import '../../features/chat/domain/usecases/send_message.dart';
import '../../features/chat/domain/usecases/get_messages.dart';
import '../../features/chat/domain/usecases/update_message.dart';
import '../../features/chat/domain/usecases/delete_message.dart';
import '../../features/chat/presentation/controller/chat_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Firebase instances
    Get.lazyPut(() => FirebaseAuth.instance);

    // Configure Firebase Database with correct region
    Get.lazyPut(() => FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: 'https://rablotask2-default-rtdb.asia-southeast1.firebasedatabase.app',
    ));

    // ========== AUTH DEPENDENCIES ==========

    // Data sources
    Get.lazyPut<AuthRemoteDataSource>(
          () => AuthRemoteDataSourceImpl(
        firebaseAuth: Get.find(),
        database: Get.find(),
      ),
      fenix: true,  // Add this - keeps it in memory
    );

    // Repositories
    Get.lazyPut<AuthRepository>(
          () => AuthRepositoryImpl(
        remoteDataSource: Get.find(),
      ),
      fenix: true,  // Add this
    );

    // Use cases
    Get.lazyPut(() => SignIn(Get.find()), fenix: true);
    Get.lazyPut(() => SignUp(Get.find()), fenix: true);
    Get.lazyPut(() => SignOut(Get.find()), fenix: true);

    // Controllers - Use put instead of lazyPut to create immediately and keep permanent
    Get.put(
      AuthController(
        signInUseCase: Get.find(),
        signUpUseCase: Get.find(),
        signOutUseCase: Get.find(),
      ),
      permanent: true,  // This keeps it alive throughout app lifecycle
    );

    // ========== CHAT DEPENDENCIES ==========

    // Data sources
    Get.lazyPut<ChatRemoteDataSource>(
          () => ChatRemoteDataSourceImpl(
        database: Get.find(),
      ),
      fenix: true,
    );

    // Repositories
    Get.lazyPut<ChatRepository>(
          () => ChatRepositoryImpl(
        remoteDataSource: Get.find(),
      ),
      fenix: true,
    );

    // Use cases
    Get.lazyPut(() => GetAllUsers(Get.find()), fenix: true);
    Get.lazyPut(() => SendMessage(Get.find()), fenix: true);
    Get.lazyPut(() => GetMessages(Get.find()), fenix: true);
    Get.lazyPut(() => UpdateMessage(Get.find()), fenix: true);
    Get.lazyPut(() => DeleteMessage(Get.find()), fenix: true);

    // Controllers - Also make ChatController permanent
    Get.put(
      ChatController(
        getAllUsersUseCase: Get.find(),
        sendMessageUseCase: Get.find(),
        getMessagesUseCase: Get.find(),
        updateMessageUseCase: Get.find(),
        deleteMessageUseCase: Get.find(),
      ),
      permanent: true,
    );
  }
}