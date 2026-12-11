import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/following_followers/data/datasources/follow_remote_data_source.dart';
import 'package:social_media_app/features/following_followers/data/model/follow_user_model.dart';

class FollowRemoteDataSourceImpl implements FollowRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firebaseFirestore;
  const FollowRemoteDataSourceImpl(this.firebaseAuth, this.firebaseFirestore);

  @override
  Future<void> addFollow(String otherUserId) async {
    final currentUserId = firebaseAuth.currentUser!.uid;

    if (currentUserId == otherUserId) return;

    final batch = firebaseFirestore.batch();

    final currentUserIdRef = firebaseFirestore
        .collection('follow')
        .doc(currentUserId)
        .collection('following')
        .doc(otherUserId);

    final otherUserIdRef = firebaseFirestore
        .collection('follow')
        .doc(otherUserId)
        .collection('followers')
        .doc(currentUserId);

    batch.set(currentUserIdRef, {'createdAt': FieldValue.serverTimestamp()});

    batch.set(otherUserIdRef, {'createdAt': FieldValue.serverTimestamp()});

    await batch.commit();
  }

  @override
  Future<void> deleteFollowing(String otherUserId) async {
    final currentUserId = firebaseAuth.currentUser!.uid;

    final batch = firebaseFirestore.batch();

    final currentUserIdRef = firebaseFirestore
        .collection('follow')
        .doc(currentUserId)
        .collection('following')
        .doc(otherUserId);

    final otherUserIdRef = firebaseFirestore
        .collection('follow')
        .doc(otherUserId)
        .collection('followers')
        .doc(currentUserId);

    batch.delete(currentUserIdRef);

    batch.delete(otherUserIdRef);

    await batch.commit();
  }

  @override
  Future<bool> isFollowing(String otherUserId) async {
    final currentUserId = firebaseAuth.currentUser!.uid;

    final snapshot = await firebaseFirestore
        .collection('follow')
        .doc(currentUserId)
        .collection('following')
        .doc(otherUserId)
        .get();

    return snapshot.exists;
  }

  @override
  Future<int> getFollowersCount(String userId) async {
    final snapshot = await firebaseFirestore
        .collection('follow')
        .doc(userId)
        .collection('followers')
        .get();

    return snapshot.docs.length;
  }

  @override
  Future<int> getFollowingCount(String userId) async {
    final snapshot = await firebaseFirestore
        .collection('follow')
        .doc(userId)
        .collection('following')
        .get();

    return snapshot.docs.length;
  }

  @override
  Future<List<FollowUserModel>> getFollowing(String userId) async {
    final followingSnapshot = await firebaseFirestore
        .collection('follow')
        .doc(userId)
        .collection('following')
        .get();

    final users = await Future.wait(
      followingSnapshot.docs.map((doc) async {
        final profileSnapshot = await firebaseFirestore
            .collection('profiles')
            .doc(doc.id)
            .get();

        final data = profileSnapshot.data();

        if (data == null) return null;

        return FollowUserModel.fromModel(data, doc.id);
      }),
    );

    return users.whereType<FollowUserModel>().toList();
  }

  @override
  Future<List<FollowUserModel>> getFollowers(String userId) async {
    final followersSnapshot = await firebaseFirestore
        .collection('follow')
        .doc(userId)
        .collection('followers')
        .get();

    final users = await Future.wait(
      followersSnapshot.docs.map((doc) async {
        final profileSnapshot = await firebaseFirestore
            .collection('profiles')
            .doc(doc.id)
            .get();
        final data = profileSnapshot.data();

        if (data == null) return null;

        return FollowUserModel.fromModel(data, doc.id);
      }),
    );
    return users.whereType<FollowUserModel>().toList();
  }

  @override
  Future<void> deleteFollowers(String otherUserId) async {
    final currentUserId = firebaseAuth.currentUser!.uid;

    final batch = firebaseFirestore.batch();

    final currentUserIdRef = firebaseFirestore
        .collection('follow')
        .doc(currentUserId)
        .collection('followers')
        .doc(otherUserId);

    final otherUserIdRef = firebaseFirestore
        .collection('follow')
        .doc(otherUserId)
        .collection('following')
        .doc(currentUserId);

    batch.delete(currentUserIdRef);
    batch.delete(otherUserIdRef);

    await batch.commit();
  }
}
