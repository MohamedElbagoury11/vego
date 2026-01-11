// data/repositories/category_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fresh_veg_app/data/models/all_model.dart';

class CategoryRepository {
  final FirebaseFirestore _firestore;

  CategoryRepository(this._firestore);

  Stream<List<CategoryModel>> getCategories() {
    return _firestore
        .collection('categories')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<CategoryModel>> searchCategories(String query) async {
    final snapshot = await _firestore
        .collection('categories')
        .orderBy('createdAt', descending: true)
        .get();
    
    final allCategories = snapshot.docs
        .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
        .toList();
    
    if (query.isEmpty) {
      return allCategories;
    }
    
    return allCategories
        .where((category) =>
            category.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<void> addCategory(CategoryModel category) async {
    await _firestore.collection('categories').add(category.toMap());
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _firestore.collection('categories').doc(category.id).update(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _firestore.collection('categories').doc(id).delete();
  }
}

// data/repositories/product_repository.dart


class ProductRepository {
  final FirebaseFirestore _firestore;

  ProductRepository(this._firestore);

  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ProductModel>> getProductsByCategory(String categoryId) {
    return _firestore
        .collection('products')
        .where('categoryId', isEqualTo: categoryId)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ProductModel>> getAllProductsForAdmin() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final snapshot = await _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    
    final allProducts = snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
    
    if (query.isEmpty) {
      return allProducts;
    }
    
    return allProducts
        .where((product) =>
            product.name.toLowerCase().contains(query.toLowerCase()) ||
            product.description.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<void> addProduct(ProductModel product) async {
    await _firestore.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(ProductModel product) async {
    await _firestore.collection('products').doc(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _firestore.collection('products').doc(id).delete();
  }
}

// data/repositories/cart_repository.dart

class CartRepository {
  final FirebaseFirestore _firestore;

  CartRepository(this._firestore);

  Future<void> setCart(String userId, List<CartItemModel> items) async {
    await _firestore.collection('carts').doc(userId).set({
      'items': items.map((e) => e.toMap()).toList(),
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<CartItemModel>> getCart(String userId) async {
    final doc = await _firestore.collection('carts').doc(userId).get();
    if (!doc.exists || (doc.data()?['items'] == null)) {
      return [];
    }
    final items = (doc.data()!['items'] as List<dynamic>?) ?? [];
    return items
        .map<CartItemModel>((data) =>
            CartItemModel.fromMap(Map<String, dynamic>.from(data as Map)))
        .toList();
  }
}

// data/repositories/order_repository.dart


class OrderRepository {
  final FirebaseFirestore _firestore;

  OrderRepository(this._firestore);

  Future<String> createOrder(OrderModel order) async {
    final docRef = await _firestore.collection('orders').add(order.toMap());
    return docRef.id;
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<OrderModel>> getAllOrders() {
    return _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    final updateData = {'status': status};
    
    // If confirming order, set delivery time
    if (status == 'confirmed') {
      updateData['deliveryTime'] = DateTime.now()
          .add(const Duration(minutes: 30))
          .millisecondsSinceEpoch
          .toString();
    }
    
    await _firestore.collection('orders').doc(orderId).update(updateData);
  }
}

// data/repositories/user_repository.dart


class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository(this._firestore);

  Future<UserModel?> getUser(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<void> updateUser(UserModel user) async {
    await _firestore.collection('users').doc(user.id).update(user.toMap());
  }

  Future<void> addAddress(String userId, AddressModel address) async {
    final user = await getUser(userId);
    if (user != null) {
      final updatedAddresses = [...user.addressList, address];
      await _firestore.collection('users').doc(userId).update({
        'addressList': updatedAddresses.map((e) => e.toMap()).toList(),
      });
    }
  }
}