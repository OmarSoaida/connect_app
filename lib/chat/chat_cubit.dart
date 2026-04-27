import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_repository.dart';

// States
abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<Map<String, dynamic>> messages;
  ChatLoaded(this.messages);
}

// Cubit
class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _repo = ChatRepository();
  StreamSubscription? _subscription;

  ChatCubit() : super(ChatInitial());

  // Start listening to the live chat
  void loadChat(String otherUserId) {
    emit(ChatLoading());
    _subscription?.cancel();

    _subscription = _repo.getMessages(otherUserId).listen((messages) {
      emit(ChatLoaded(messages));
    });
  }

  // Send a message
  Future<void> sendMessage(String text, String receiverId) async {
    if (text.trim().isEmpty) return;
    try {
      await _repo.sendMessage(text, receiverId);
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
