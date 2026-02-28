import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/auth_service.dart';

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({});

  final _db = FirebaseFirestore.instance;

  void init(String uid) {
    _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .listen((snap) {
      state = snap.docs.map((d) => d.id).toSet();
    });
  }

  Future<void> toggle(String uid, String itemId) async {
    final ref = _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(itemId);

    if (state.contains(itemId)) {
      await ref.delete();
      state = {...state}..remove(itemId);
    } else {
      await ref.set({'savedAt': FieldValue.serverTimestamp()});
      state = {...state, itemId};
    }
  }

  bool isFavorite(String itemId) => state.contains(itemId);
}

final favoritesProvider =
StateNotifierProvider<FavoritesNotifier, Set<String>>(
        (ref) => FavoritesNotifier());