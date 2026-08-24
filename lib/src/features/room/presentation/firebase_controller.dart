import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';

class FirebaseController {
  // Singleton
  static final FirebaseController _instance = FirebaseController._internal();
  factory FirebaseController() => _instance;
  FirebaseController._internal();

  Timer? _timer;
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('room_users');

  // Store or update user data
  Future<void> storeUserData(int userId, UserInRoomModel userData) async {
    final docRef = _collection.doc(userId.toString());
    final docSnapshot = await docRef.get();

    final data = {
      'user_id': userId,
      'user_data': userData.toMap(),
      'exit_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (!docSnapshot.exists) {
      await docRef.set(data);
      Methods.printLog('User data stored (new): $data');
    } else {
      await docRef.update({
        'user_data': userData.toMap(),
        'exit_at': DateTime.now().toUtc().toIso8601String(),
      });
      Methods.printLog('User data updated: $data');
    }
  }

  // Get single user data
  Future<UserInRoomModel?> getUserData(int userId) async {
    try {
      final docSnapshot = await _collection.doc(userId.toString()).get();
      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        Methods.printLog("User data: $data");
        return UserInRoomModel.fromMap(data['user_data']);
      }
      return null;
    } catch (e) {
      Methods.printLog('Error fetching user data: $e');
      return null;
    }
  }

  // Get multiple users data in batches
  Future<Map<int, UserInRoomModel>> getUsersData(List<int> userIds) async {
    final Map<int, UserInRoomModel> result = {};
    if (userIds.isEmpty) return result;

    const batchSize = 10;

    for (int i = 0; i < userIds.length; i += batchSize) {
      final batchIds = userIds.sublist(
          i, i + batchSize > userIds.length ? userIds.length : i + batchSize);

      try {
        final querySnapshot =
            await _collection.where('user_id', whereIn: batchIds).get();

        for (final doc in querySnapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final userId = data['user_id'] as int;
          result[userId] = UserInRoomModel.fromMap(data['user_data']);
        }
      } catch (e) {
        Methods.printLog('Error fetching users data batch: $e');
      }
    }

    return result;
  }

  // Delete user data
  Future<void> deleteUserData(int userId) async {
    await _collection.doc(userId.toString()).delete();
    Methods.printLog('User data deleted for userId: $userId');
  }

  // Mark user leaving
  Future<void> userLeave(int userId) async {
    await _collection.doc(userId.toString()).update({
      'exit_at': DateTime.now().toUtc().toIso8601String(),
    });
    Methods.printLog('User exit_at updated for userId: $userId');
  }

  // Start periodic updating exit_at
  void startUpdatingExitAt(int userId) {
    _timer = Timer.periodic(const Duration(minutes: 5), (timer) async {
      await updateExitAt(userId);
    });
  }

  // Update exit_at timestamp
  Future<void> updateExitAt(int userId) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await _collection.doc(userId.toString()).update({'exit_at': now});
      Methods.printLog("Updated exit_at: $now");
    } catch (e) {
      Methods.printLog("Error updating exit_at: $e");
    }
  }

  // Stop periodic timer
  void dispose() {
    _timer?.cancel();
  }
}
