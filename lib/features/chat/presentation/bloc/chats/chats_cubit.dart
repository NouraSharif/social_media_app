import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/chat/domain/entities/chat.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/get_unread_message_count.dart';
import 'package:social_media_app/features/chat/domain/usecases/chats/delete_chat.dart';
import 'package:social_media_app/features/chat/domain/usecases/chats/get_chats.dart';
import 'package:social_media_app/features/chat/domain/usecases/chats/get_chats_with_unread_messages.dart';
import 'package:social_media_app/features/chat/presentation/bloc/chats/chats_state.dart';

class ChatsCubit extends Cubit<ChatsState> {
  final GetChatsUseCase _getChatsUseCase;
  final DeleteChatUseCase _deleteChatUseCase;
  StreamSubscription<List<ChatEntity>>? _chatsSubscription;
  final GetUnreadMessageCountUseCase _getUnreadMessageCountUseCase;
  final GetChatsWithUnreadMessagesUseCase _getChatsWithUnreadMessagesUseCase;

  ChatsCubit({
    required GetChatsUseCase getChatsUseCase,
    required this._deleteChatUseCase,
    required this._getUnreadMessageCountUseCase,
    required this._getChatsWithUnreadMessagesUseCase,
  }) : _getChatsUseCase = getChatsUseCase,
       super(ChatsInitial());

  void getChats() {
    emit(ChatsLoading());

    _chatsSubscription?.cancel();

    _chatsSubscription = _getChatsUseCase().listen(
      (chats) {
        emit(ChatsLoaded(chats));
      },
      onError: (error) {
        emit(ChatsFailure(error.toString()));
      },
    );
  }

  Future<void> deleteChat(String chatId) async {
    await _deleteChatUseCase.call(chatId);
  }

  @override
  Future<void> close() async {
    await _chatsSubscription?.cancel();
    return super.close();
  }

  Future<int> getUnreadMessageCount(String chatId) async {
    final unreadMessageCount = await _getUnreadMessageCountUseCase.call(chatId);
    return unreadMessageCount;
  }

  void getChatsWithUnreadMessages() {
    emit(ChatsLoading());

    _chatsSubscription?.cancel();

    _chatsSubscription = _getChatsWithUnreadMessagesUseCase.call().listen(
      (chats) => emit(UnreadChatsLoaded(chats)),
      onError: (error) => emit(ChatsFailure(error.toString())),
    );
  }
}
