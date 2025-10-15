import 'package:get/get.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/delete_message.dart';
import '../../domain/usecases/get_all_users.dart';
import '../../domain/usecases/get_messages.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/update_message.dart';

class ChatController extends GetxController {
  final GetAllUsers getAllUsersUseCase;
  final SendMessage sendMessageUseCase;
  final GetMessages getMessagesUseCase;
  final UpdateMessage updateMessageUseCase;
  final DeleteMessage deleteMessageUseCase;

  ChatController({
    required this.getAllUsersUseCase,
    required this.sendMessageUseCase,
    required this.getMessagesUseCase,
    required this.updateMessageUseCase,
    required this.deleteMessageUseCase,
  });

  // Observable variables
  final RxList<UserEntity> _users = <UserEntity>[].obs;
  List<UserEntity> get users => _users;

  final RxBool _isLoadingUsers = false.obs;
  bool get isLoadingUsers => _isLoadingUsers.value;

  final RxBool _isSendingMessage = false.obs;
  bool get isSendingMessage => _isSendingMessage.value;

  final RxString _errorMessage = ''.obs;
  String get errorMessage => _errorMessage.value;

  // Load all users
  Future<void> loadUsers(String currentUserId) async {
    _isLoadingUsers.value = true;
    _errorMessage.value = '';

    final result = await getAllUsersUseCase(currentUserId);

    result.fold(
          (failure) {
        _errorMessage.value = failure.message;
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (usersList) {
        _users.value = usersList;
        print('✅ Loaded ${usersList.length} users');
      },
    );

    _isLoadingUsers.value = false;
  }

  // Send a message
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    if (message.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Message cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _isSendingMessage.value = true;

    final params = SendMessageParams(
      senderId: senderId,
      receiverId: receiverId,
      message: message.trim(),
    );

    final result = await sendMessageUseCase(params);

    result.fold(
          (failure) {
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (_) {
        print('✅ Message sent successfully');
      },
    );

    _isSendingMessage.value = false;
  }

  // Get messages stream
  Stream<List<MessageEntity>> getMessages({
    required String userId1,
    required String userId2,
  }) {
    final params = GetMessagesParams(
      userId1: userId1,
      userId2: userId2,
    );

    return getMessagesUseCase(params).map((either) {
      return either.fold(
            (failure) {
          print('❌ Error loading messages: ${failure.message}');
          return <MessageEntity>[];
        },
            (messages) => messages,
      );
    });
  }

  // Update a message
  Future<void> updateMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
    required String newMessage,
  }) async {
    if (newMessage.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Message cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final params = UpdateMessageParams(
      messageId: messageId,
      senderId: senderId,
      receiverId: receiverId,
      newMessage: newMessage.trim(),
    );

    final result = await updateMessageUseCase(params);

    result.fold(
          (failure) {
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (_) {
        Get.snackbar(
          'Success',
          'Message updated',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  // Delete a message
  Future<void> deleteMessage({
    required String messageId,
    required String senderId,
    required String receiverId,
  }) async {
    final params = DeleteMessageParams(
      messageId: messageId,
      senderId: senderId,
      receiverId: receiverId,
    );

    final result = await deleteMessageUseCase(params);

    result.fold(
          (failure) {
        Get.snackbar(
          'Error',
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
          (_) {
        Get.snackbar(
          'Success',
          'Message deleted',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  // Clear error
  void clearError() {
    _errorMessage.value = '';
  }
}