import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

// ── User ─────────────────────────────────────────────────────────────────────
class UserModel extends Equatable {
  final String uid;
  final String role;
  const UserModel({required this.uid, required this.role});

  factory UserModel.fromFirestore(String uid, Map<String, dynamic> data) =>
      UserModel(uid: uid, role: data['role'] ?? 'CUSTOMER');

  bool get isAdmin    => role == 'SUPER_ADMIN';
  bool get isVendor   => role == 'VENDOR';
  bool get isCustomer => role == 'CUSTOMER';

  @override
  List<Object?> get props => [uid, role];
}

// ── College ───────────────────────────────────────────────────────────────────
class CollegeModel extends Equatable {
  final String id;
  final String name;
  final String city;
  final bool isActive;
  final DateTime? createdAt;

  const CollegeModel({required this.id, required this.name, required this.city,
    required this.isActive, this.createdAt});

  factory CollegeModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CollegeModel(id: doc.id, name: d['name'] ?? '', city: d['city'] ?? '',
        isActive: d['isActive'] ?? true,
        createdAt: (d['createdAt'] as Timestamp?)?.toDate());
  }

  Map<String, dynamic> toMap() => {
    'name': name, 'city': city, 'isActive': isActive,
    'createdAt': FieldValue.serverTimestamp()
  };

  @override
  List<Object?> get props => [id, name, city, isActive];
}

// ── Canteen ───────────────────────────────────────────────────────────────────
class CanteenModel extends Equatable {
  final String id;
  final String name;
  final String collegeId;
  final bool isActive;
  final DateTime? createdAt;

  const CanteenModel({required this.id, required this.name, required this.collegeId,
    required this.isActive, this.createdAt});

  factory CanteenModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CanteenModel(id: doc.id, name: d['name'] ?? '', collegeId: d['collegeId'] ?? '',
        isActive: d['isActive'] ?? true,
        createdAt: (d['createdAt'] as Timestamp?)?.toDate());
  }

  Map<String, dynamic> toMap() => {
    'name': name, 'collegeId': collegeId, 'isActive': isActive,
    'createdAt': FieldValue.serverTimestamp()
  };

  @override
  List<Object?> get props => [id, name, collegeId, isActive];
}

// ── Vendor ────────────────────────────────────────────────────────────────────
class VendorModel extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String collegeId;
  final String canteenId;
  final bool isActive;
  final DateTime? createdAt;

  const VendorModel({required this.uid, required this.name, required this.email,
    required this.collegeId, required this.canteenId, required this.isActive,
    this.createdAt});

  factory VendorModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return VendorModel(uid: doc.id, name: d['name'] ?? '', email: d['email'] ?? '',
        collegeId: d['collegeId'] ?? '', canteenId: d['canteenId'] ?? '',
        isActive: d['isActive'] ?? true,
        createdAt: (d['createdAt'] as Timestamp?)?.toDate());
  }

  Map<String, dynamic> toMap() => {
    'name': name, 'email': email, 'collegeId': collegeId, 'canteenId': canteenId,
    'isActive': isActive, 'createdAt': FieldValue.serverTimestamp()
  };

  @override
  List<Object?> get props => [uid, name, email, collegeId, canteenId, isActive];
}

// ── SuperMenuItem ─────────────────────────────────────────────────────────────
class SuperMenuItem extends Equatable {
  final String id;
  final String name;
  final String category;
  final double basePrice;
  final bool isActive;
  final String? imageUrl;
  final DateTime? createdAt;

  const SuperMenuItem({required this.id, required this.name, required this.category,
    required this.basePrice, required this.isActive, this.imageUrl, this.createdAt});

  factory SuperMenuItem.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return SuperMenuItem(id: doc.id, name: d['name'] ?? '', category: d['category'] ?? '',
        basePrice: (d['basePrice'] ?? 0).toDouble(), isActive: d['isActive'] ?? true,
        imageUrl: d['imageUrl'],
        createdAt: (d['createdAt'] as Timestamp?)?.toDate());
  }

  Map<String, dynamic> toMap() => {
    'name': name, 'category': category, 'basePrice': basePrice,
    'isActive': isActive, 'imageUrl': imageUrl,
    'createdAt': FieldValue.serverTimestamp()
  };

  @override
  List<Object?> get props => [id, name, category, basePrice];
}

// ── VendorMenuItem ────────────────────────────────────────────────────────────
class VendorMenuItem extends Equatable {
  final String itemId;
  final bool isAvailable;
  final double? priceOverride;
  final String? name;
  final String? category;
  final double? basePrice;
  final String? imageUrl;

  const VendorMenuItem({required this.itemId, required this.isAvailable,
    this.priceOverride, this.name, this.category, this.basePrice, this.imageUrl});

  double get effectivePrice => priceOverride ?? basePrice ?? 0;

  factory VendorMenuItem.fromFirestore(DocumentSnapshot doc, {SuperMenuItem? superItem}) {
    final d = doc.data() as Map<String, dynamic>;
    return VendorMenuItem(
      itemId: doc.id,
      isAvailable: d['isAvailable'] ?? true,
      priceOverride: (d['priceOverride'] as num?)?.toDouble(),
      name: superItem?.name, category: superItem?.category,
      basePrice: superItem?.basePrice, imageUrl: superItem?.imageUrl,
    );
  }

  Map<String, dynamic> toMap() => {'isAvailable': isAvailable, 'priceOverride': priceOverride};

  @override
  List<Object?> get props => [itemId, isAvailable, priceOverride];
}

// ── Order ─────────────────────────────────────────────────────────────────────
enum OrderStatus { pending, accepted, completed, rejected }

extension OrderStatusX on OrderStatus {
  String get value => name.toUpperCase();

  static OrderStatus fromString(String s) {
    switch (s) {
      case 'ACCEPTED':  return OrderStatus.accepted;
      case 'COMPLETED': return OrderStatus.completed;
      case 'REJECTED':  return OrderStatus.rejected;
      default:          return OrderStatus.pending;
    }
  }
}

class OrderItem extends Equatable {
  final String itemId;
  final String name;
  final double price;
  final int quantity;

  const OrderItem({required this.itemId, required this.name,
    required this.price, required this.quantity});

  factory OrderItem.fromMap(Map<String, dynamic> d) => OrderItem(
      itemId: d['itemId'] ?? '', name: d['name'] ?? '',
      price: (d['price'] ?? 0).toDouble(), quantity: d['quantity'] ?? 1);

  Map<String, dynamic> toMap() =>
      {'itemId': itemId, 'name': name, 'price': price, 'quantity': quantity};

  double get subtotal => price * quantity;

  @override
  List<Object?> get props => [itemId, quantity];
}

class OrderModel extends Equatable {
  final String id;
  final String userId;
  final String vendorUid;
  final String collegeId;
  final String canteenId;
  final List<OrderItem> items;
  final OrderStatus status;
  final double totalAmount;
  final DateTime? createdAt;

  const OrderModel({required this.id, required this.userId, required this.vendorUid,
    required this.collegeId, required this.canteenId, required this.items,
    required this.status, required this.totalAmount, this.createdAt});

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id, userId: d['userId'] ?? '', vendorUid: d['vendorUid'] ?? '',
      collegeId: d['collegeId'] ?? '', canteenId: d['canteenId'] ?? '',
      items: (d['items'] as List? ?? []).map((i) => OrderItem.fromMap(i)).toList(),
      status: OrderStatusX.fromString(d['status'] ?? 'PENDING'),
      totalAmount: (d['totalAmount'] ?? 0).toDouble(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId, 'vendorUid': vendorUid, 'collegeId': collegeId, 'canteenId': canteenId,
    'items': items.map((i) => i.toMap()).toList(), 'status': status.value,
    'totalAmount': totalAmount, 'createdAt': FieldValue.serverTimestamp()
  };

  @override
  List<Object?> get props => [id, status, totalAmount];
}