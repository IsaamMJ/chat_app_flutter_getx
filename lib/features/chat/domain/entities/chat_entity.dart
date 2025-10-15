import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';
import 'message_entity.dart';

class ChatEntity extends Equatable {
  final UserEntity user;
  final MessageEntity? lastMessage;
  final int unreadCount;

  const ChatEntity({
    required this.user,
    this.lastMessage,
    this.unreadCount = 0,
  });

  @override
  List<Object?> get props => [user, lastMessage, unreadCount];
}