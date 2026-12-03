import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/chat/data/datasource/chat/chat_remote_data_source.dart';
import 'package:social_media_app/features/chat/data/model/message_model.dart';
import 'package:social_media_app/features/chat/domain/entities/message.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  const ChatRemoteDataSourceImpl(this._firestore, this._auth);

  @override
  Future<void> sendMessage(Message message) async {
    final currentUserId = _auth.currentUser?.uid;

    if (currentUserId == null) {
      throw Exception('User is not authenticated');
    }

    if (currentUserId == message.receiverId) {
      throw Exception('You cannot send a message to yourself');
    }

    final participants = [currentUserId, message.receiverId]..sort();

    final chatId = base64Url.encode(utf8.encode(participants.join('|')));

    final chatRef = _firestore.collection('chats').doc(chatId);

    try {
      final chatDoc = await chatRef.get();
      final isNewChat = !chatDoc.exists;

      final messageRef = chatRef.collection('messages').doc();

      final batch = _firestore.batch();
      final timestamp = FieldValue.serverTimestamp();

      // Create message
      batch.set(messageRef, {
        'senderId': currentUserId,
        'receiverId': message.receiverId,
        'text': message.text,
        'image': message.image,
        'timestamp': timestamp,
        'isRead': false,
      });

      if (isNewChat) {
        // Create new chat with first message
        batch.set(chatRef, {
          'participants': participants,
          'createdAt': timestamp,
          'lastMessage': message.text,
          'lastMessageAt': timestamp,
          'lastMessageSenderId': currentUserId,
          'hiddenFor': <String>[],
          'hasMessages': true,
        });
      } else {
        // Update existing chat
        batch.update(chatRef, {
          'lastMessage': message.text,
          'lastMessageAt': timestamp,
          'lastMessageSenderId': currentUserId,
          'hiddenFor': FieldValue.arrayRemove([
            currentUserId,
            message.receiverId,
          ]),
          'hasMessages': true,
        });
      }

      await batch.commit();
    } on FirebaseException {
      rethrow;
    }
  }

  @override
  Stream<List<Message>> getMessages(String chatId) {
    final currentUserId = _auth.currentUser?.uid;

    if (currentUserId == null) {
      return Stream.error(Exception('User is not authenticated'));
    }

    final chatRef = _firestore.collection('chats').doc(chatId);

    return chatRef.snapshots(includeMetadataChanges: true).asyncExpand((
      chatSnapshot,
    ) {
      if (!chatSnapshot.exists) {
        return Stream.value(<Message>[]);
      }

      final participants = chatSnapshot.data()?['participants'];

      if (participants is! List || !participants.contains(currentUserId)) {
        return Stream.error(
          Exception('Current user is not a participant in this chat'),
        );
      }

      // Wait until chat is committed to the server
      if (chatSnapshot.metadata.hasPendingWrites) {
        return Stream.value(<Message>[]);
      }

      return chatRef
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => MessageModel.fromJson(doc.data()))
                .toList(),
          );
    });
  }

  @override
  Future<String> getOrCreateChat(String otherUserId) async {
    final currentUserId = _auth.currentUser?.uid;

    if (currentUserId == null) {
      throw Exception('User is not authenticated');
    }

    if (currentUserId == otherUserId) {
      throw Exception('You cannot chat with yourself');
    }

    final participants = [currentUserId, otherUserId]..sort();

    // Search for an existing conversation
    final snapshot = await _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .get();

    final existingChat = snapshot.docs.where((doc) {
      final ids = List<String>.from(doc.data()['participants'] ?? []);

      return ids.length == 2 &&
          ids.contains(currentUserId) &&
          ids.contains(otherUserId);
    }).firstOrNull;

    if (existingChat != null) {
      return existingChat.id;
    }

    // Return deterministic ID without creating an empty chat
    return base64Url.encode(utf8.encode(participants.join('|')));
  }

  @override
  Future<int> getUnreadMessageCount(String chatId) async {
    final currentUserId = _auth.currentUser?.uid;

    if (currentUserId == null) {
      throw Exception('User is not authenticated');
    }

    final result = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiverId', isEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .count()
        .get();

    return result.count ?? 0;
  }

  @override
  Future<void> markMessagesAsRead(String chatId) async {
    final currentUserId = _auth.currentUser?.uid;

    if (currentUserId == null) {
      throw Exception('User is not authenticated');
    }

    // Check chat existence and participation
    final chatDoc = await _firestore.collection('chats').doc(chatId).get();

    if (!chatDoc.exists) return;

    final participants = List<String>.from(
      chatDoc.data()?['participants'] ?? [],
    );

    if (!participants.contains(currentUserId)) {
      throw Exception('Current user is not a participant in this chat');
    }

    // Get unread messages received by current user
    final messagesSnapshot = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiverId', isEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .get();

    if (messagesSnapshot.docs.isEmpty) return;

    // Update all unread messages
    final batch = _firestore.batch();

    for (final message in messagesSnapshot.docs) {
      batch.update(message.reference, {'isRead': true});
    }

    await batch.commit();
  }
}
