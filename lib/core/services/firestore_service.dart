import 'package:cloud_firestore/cloud_firestore.dart';
import '../../shared/models/models.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // ── Users ──────────────────────────────────────────────────────────────────
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(uid, doc.data()!);
  }

  Future<void> createUser(String uid, String role) =>
      _db.collection('users').doc(uid).set({'role': role});

  // ── Customer Profile ───────────────────────────────────────────────────────
  Future<void> createCustomerProfile(String uid, Map<String, dynamic> data) =>
      _db.collection('customers').doc(uid).set({
        'name':      data['name'],
        'email':     data['email'],
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<Map<String, dynamic>?> getCustomerProfile(String uid) async {
    final doc = await _db.collection('customers').doc(uid).get();
    if (!doc.exists) return null;
    return {'id': doc.id, ...doc.data()!};
  }

  // ── Colleges ───────────────────────────────────────────────────────────────
  Stream<List<CollegeModel>> watchColleges({bool activeOnly = false}) {
    Query q = _db.collection('colleges');
    if (activeOnly) q = q.where('isActive', isEqualTo: true);
    return q.snapshots()
        .map((s) => s.docs.map(CollegeModel.fromFirestore).toList());
  }

  Future<void> createCollege(Map<String, dynamic> data) =>
      _db.collection('colleges').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> updateCollege(String id, Map<String, dynamic> data) =>
      _db.collection('colleges').doc(id).update(data);

  // ── Canteens ───────────────────────────────────────────────────────────────
  Stream<List<CanteenModel>> watchCanteens(String collegeId,
      {bool activeOnly = false}) {
    Query q = _db.collection('canteens')
        .where('collegeId', isEqualTo: collegeId);
    if (activeOnly) q = q.where('isActive', isEqualTo: true);
    return q.snapshots()
        .map((s) => s.docs.map(CanteenModel.fromFirestore).toList());
  }

  Future<CanteenModel?> getCanteen(String canteenId) async {
    final doc = await _db.collection('canteens').doc(canteenId).get();
    if (!doc.exists) return null;
    return CanteenModel.fromFirestore(doc);
  }

  Stream<CanteenModel?> watchCanteen(String canteenId) =>
      _db.collection('canteens').doc(canteenId).snapshots().map(
            (doc) => doc.exists ? CanteenModel.fromFirestore(doc) : null,
      );

  Future<void> createCanteen(Map<String, dynamic> data) =>
      _db.collection('canteens').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> updateCanteen(String id, Map<String, dynamic> data) =>
      _db.collection('canteens').doc(id).update(data);

  Future<void> updateCanteenStatus(String canteenId, bool isActive) =>
      _db.collection('canteens').doc(canteenId).update({'isActive': isActive});

  // ── Vendors ────────────────────────────────────────────────────────────────
  Stream<List<VendorModel>> watchVendors() =>
      _db.collection('vendors')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(VendorModel.fromFirestore).toList());

  Future<VendorModel?> getVendor(String uid) async {
    final doc = await _db.collection('vendors').doc(uid).get();
    if (!doc.exists) return null;
    return VendorModel.fromFirestore(doc);
  }

  Future<void> createVendor(String uid, Map<String, dynamic> data) =>
      _db.collection('vendors').doc(uid).set({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> updateVendorStatus(String uid, bool isActive) =>
      _db.collection('vendors').doc(uid).update({'isActive': isActive});

  Stream<List<VendorModel>> watchVendorsByCanteen(String canteenId) =>
      _db.collection('vendors')
          .where('canteenId', isEqualTo: canteenId)
          .snapshots()
          .map((s) => s.docs.map(VendorModel.fromFirestore).toList());

  // ── SuperMenu ──────────────────────────────────────────────────────────────
  Stream<List<SuperMenuItem>> watchSuperMenu() =>
      _db.collection('superMenu')
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((s) => s.docs.map(SuperMenuItem.fromFirestore).toList());

  Future<SuperMenuItem?> getSuperMenuItem(String itemId) async {
    final doc = await _db.collection('superMenu').doc(itemId).get();
    if (!doc.exists) return null;
    return SuperMenuItem.fromFirestore(doc);
  }

  Future<void> addSuperMenuItem(Map<String, dynamic> data) =>
      _db.collection('superMenu').add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });

  // ── Vendor Menu ────────────────────────────────────────────────────────────
  Stream<List<VendorMenuItem>> watchVendorMenu(String vendorUid) {
    return _db
        .collection('vendorMenus')
        .doc(vendorUid)
        .collection('items')
        .snapshots()
        .asyncMap((snap) async {
      final items = <VendorMenuItem>[];
      for (final doc in snap.docs) {
        final superItem = await getSuperMenuItem(doc.id);
        items.add(VendorMenuItem.fromFirestore(doc, superItem: superItem));
      }
      return items;
    });
  }

  Future<void> addItemToVendorMenu(
      String vendorUid, String itemId, double? priceOverride) =>
      _db
          .collection('vendorMenus')
          .doc(vendorUid)
          .collection('items')
          .doc(itemId)
          .set({'isAvailable': true, 'priceOverride': priceOverride});

  Future<void> removeItemFromVendorMenu(String vendorUid, String itemId) =>
      _db
          .collection('vendorMenus')
          .doc(vendorUid)
          .collection('items')
          .doc(itemId)
          .delete();

  Future<void> toggleVendorMenuItemAvailability(
      String vendorUid, String itemId, bool val) =>
      _db
          .collection('vendorMenus')
          .doc(vendorUid)
          .collection('items')
          .doc(itemId)
          .update({'isAvailable': val});

  Future<void> updateVendorMenuItemPrice(
      String vendorUid, String itemId, double? price) =>
      _db
          .collection('vendorMenus')
          .doc(vendorUid)
          .collection('items')
          .doc(itemId)
          .update({'priceOverride': price});

  // ── Orders ─────────────────────────────────────────────────────────────────
  Stream<List<OrderModel>> watchVendorOrders(String vendorUid) =>
      _db
          .collection('orders')
          .where('vendorUid', isEqualTo: vendorUid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(OrderModel.fromFirestore).toList());

  Stream<List<OrderModel>> watchCustomerOrders(String userId) =>
      _db
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(OrderModel.fromFirestore).toList());

  Future<String> createOrder(Map<String, dynamic> data) async {
    final ref = await _db.collection('orders').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) =>
      _db
          .collection('orders')
          .doc(orderId)
          .update({'status': status.value});
}