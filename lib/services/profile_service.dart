
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> get _userDocument {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('No user is currently signed in.');
    }

    return _firestore.collection('users').doc(user.uid);
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _userDocument.set({
      'firstName': profile.firstName,
      'lastName': profile.lastName,
      'email': profile.email,
      'avatarUrl': profile.avatarImageUrl,
      'boatName': profile.boatName,
      'boatYear': profile.boatYear,
      'boatMakeModel': profile.boatMakeModel,
      'boatPhotoUrl': profile.boatImageUrl,
      'homeport': profile.homeport,
      'latitude': profile.latitude,
      'longitude': profile.longitude,
    }, SetOptions(merge: true));
  }

  Future<UserProfile?> getProfile() async {
    final snapshot = await _userDocument.get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    final data = snapshot.data()!;
    final user = _auth.currentUser;

    return UserProfile(
      uid: user?.uid,
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      email: user?.email ?? data['email'] as String? ?? '',
      avatarImageUrl: data['avatarUrl'] as String?,
      boatName: data['boatName'] as String?,
      boatYear: (data['boatYear'] as num?)?.toInt(),
      boatMakeModel: data['boatMakeModel'] as String?,
      boatImageUrl: data['boatPhotoUrl'] as String?,
      homeport: data['homeport'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }
  Future<void> ensureProfileExists() async {
  final snapshot = await _userDocument.get();

  if (!snapshot.exists) {
    final user = _auth.currentUser;

    await _userDocument.set({
      'email': user?.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
}
