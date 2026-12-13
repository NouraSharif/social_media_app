import 'package:equatable/equatable.dart';

class Message extends Equatable {
  final String senderId;
  final String receiverId;
  final String text;
  final String? image;
  final DateTime? timestamp;
  final bool isRead;

  const Message({
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.image,
    required this.timestamp,
    required this.isRead,
  });

  @override
  List<Object?> get props => [
    senderId,
    receiverId,
    text,
    image,
    timestamp,
    isRead,
  ];
}
