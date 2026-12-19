import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favorites = {};
  final Set<String> _likedPosts = {};

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;
  Completer<void>? _initialLoadCompleter;
  String? _currentUid;

  FavoriteProvider() {
    FirebaseAuth.instance.authStateChanges().listen(_onAuthChanged);
  }

  Set<String> get favorites => _favorites;
  Set<String> get likedPosts => _likedPosts;

  bool isFavorite(String driverName) => _favorites.contains(driverName);

  bool isPostLiked(String postKey) => _likedPosts.contains(postKey);

  void _onAuthChanged(User? user) {
    _docSub?.cancel();
    _docSub = null;

    if (user == null) {
      _currentUid = null;
      _favorites.clear();
      _likedPosts.clear();
      _initialLoadCompleter = null;
      notifyListeners();
      return;
    }

    if (_currentUid != user.uid) {
      _favorites.clear();
      _likedPosts.clear();
      _currentUid = user.uid;
    }

    final completer = Completer<void>();
    _initialLoadCompleter = completer;

    _docSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen(
      (snapshot) {
        if (snapshot.exists) {
          final data = snapshot.data();
          final favList = (data?['favorites'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toSet() ??
              <String>{};
          final likeList = (data?['likedPosts'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toSet() ??
              <String>{};

          _favorites
            ..clear()
            ..addAll(favList);
          _likedPosts
            ..clear()
            ..addAll(likeList);
        }
        if (!completer.isCompleted) completer.complete();
        notifyListeners();
      },
      onError: (_) {
        if (!completer.isCompleted) completer.complete();
      },
    );
  }

  Future<void> _waitForInitialLoad() async {
    final c = _initialLoadCompleter;
    if (c != null && !c.isCompleted) {
      await c.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () {},
      );
    }
  }

  Future<void> toggleFavorite(
    String driverName, {
    bool forceFavorite = false,
  }) async {
    await _waitForInitialLoad();
    if (forceFavorite) {
      _favorites.add(driverName);
    } else if (_favorites.contains(driverName)) {
      _favorites.remove(driverName);
    } else {
      _favorites.add(driverName);
    }
    notifyListeners();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {
          'uid': user.uid,
          'favorites': _favorites.toList(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Failed to sync favorites: $e');
    }
  }

  Future<void> togglePostLike(
    String postKey, {
    bool forceLike = false,
  }) async {
    await _waitForInitialLoad();
    if (forceLike) {
      _likedPosts.add(postKey);
    } else if (_likedPosts.contains(postKey)) {
      _likedPosts.remove(postKey);
    } else {
      _likedPosts.add(postKey);
    }
    notifyListeners();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {
          'uid': user.uid,
          'likedPosts': _likedPosts.toList(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Failed to sync post likes: $e');
    }
  }

  @override
  void dispose() {
    _docSub?.cancel();
    super.dispose();
  }
}
