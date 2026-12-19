import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  User? _user;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userDocSub;

  String? _photoBase64;
  Uint8List? _cachedPhotoBytes;
  String? _photoUrl;
  String? _displayName;
  bool _profileLoaded = false;

  bool get isLoggedIn => _isLoggedIn;
  User? get user => _user;
  String? get photoBase64 => _photoBase64;
  Uint8List? get photoBytes => _cachedPhotoBytes;
  String? get photoUrl =>
      (_photoUrl != null && _photoUrl!.isNotEmpty) ? _photoUrl : _user?.photoURL;
  String get displayName => (_displayName != null && _displayName!.isNotEmpty)
      ? _displayName!
      : (_user?.displayName?.isNotEmpty == true
          ? _user!.displayName!
          : 'F1 Enthusiast');
  bool get isProfileLoading => _isLoggedIn && !_profileLoaded;

  AuthProvider() {
    FirebaseAuth.instance.authStateChanges().listen((User? firebaseUser) {
      _userDocSub?.cancel();
      _userDocSub = null;

      if (firebaseUser != null) {
        _isLoggedIn = true;
        _user = firebaseUser;
        _photoUrl = firebaseUser.photoURL;
        _displayName = firebaseUser.displayName;
        _profileLoaded = false;
        _subscribeUserProfile(firebaseUser);
      } else {
        _isLoggedIn = false;
        _user = null;
        _photoBase64 = null;
        _cachedPhotoBytes = null;
        _photoUrl = null;
        _displayName = null;
        _profileLoaded = false;
      }
      notifyListeners();
    });
  }

  void _subscribeUserProfile(User firebaseUser) {
    _userDocSub = FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser.uid)
        .snapshots()
        .listen(
      (snapshot) {
        _profileLoaded = true;
        if (snapshot.exists) {
          final data = snapshot.data();
          final nextBase64 = data?['photoBase64'] as String?;
          if (nextBase64 != _photoBase64) {
            _photoBase64 = nextBase64;
            if (nextBase64 != null && nextBase64.isNotEmpty) {
              try {
                _cachedPhotoBytes = base64Decode(nextBase64);
              } catch (_) {
                _cachedPhotoBytes = null;
              }
            } else {
              _cachedPhotoBytes = null;
            }
          }

          final docPhotoUrl = data?['photoURL'] as String?;
          if (docPhotoUrl != null && docPhotoUrl.isNotEmpty) {
            _photoUrl = docPhotoUrl;
          } else if (firebaseUser.photoURL != null &&
              firebaseUser.photoURL!.isNotEmpty) {
            _photoUrl = firebaseUser.photoURL;
            // Sinkronkan foto Gmail ke Firestore jika dokumen user belum punya photoURL.
            FirebaseFirestore.instance
                .collection('users')
                .doc(firebaseUser.uid)
                .set(
              {
                'uid': firebaseUser.uid,
                'photoURL': firebaseUser.photoURL,
              },
              SetOptions(merge: true),
            ).catchError((_) {});
          }

          final docName = data?['name'] as String?;
          if (docName != null && docName.isNotEmpty) {
            _displayName = docName;
          }
        }
        notifyListeners();
      },
      onError: (_) {
        _profileLoaded = true;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _userDocSub?.cancel();
    super.dispose();
  }
}
