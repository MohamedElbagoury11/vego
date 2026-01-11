// data/models/user_model.dart
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final List<AddressModel> addressList;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.addressList,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      addressList: (map['addressList'] as List<dynamic>?)
              ?.map((e) => AddressModel.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'addressList': addressList.map((e) => e.toMap()).toList(),
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [id, name, phone, addressList, createdAt];
}

class AddressModel extends Equatable {
  final double lat;
  final double lng;
  final String details;
  final String label;

  const AddressModel({
    required this.lat,
    required this.lng,
    required this.details,
    required this.label,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      details: map['details'] ?? '',
      label: map['label'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lat': lat,
      'lng': lng,
      'details': details,
      'label': label,
    };
  }

  @override
  List<Object?> get props => [lat, lng, details, label];
}

// data/models/category_model.dart
class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String imageUrl;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.createdAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: id,
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [id, name, imageUrl, createdAt];
}

// data/models/product_model.dart
class ProductModel extends Equatable {
  final String id;
  final String name;
  final String categoryId;
  final double price;
  final double discount;
  final double finalPrice;
  final String imageUrl;
  final String description;
  final bool isAvailable;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    required this.discount,
    required this.finalPrice,
    required this.imageUrl,
    required this.description,
    required this.isAvailable,
    required this.createdAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    final price = (map['price'] ?? 0.0).toDouble();
    final discount = (map['discount'] ?? 0.0).toDouble();
    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      categoryId: map['categoryId'] ?? '',
      price: price,
      discount: discount,
      finalPrice: price - discount,
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'categoryId': categoryId,
      'price': price,
      'discount': discount,
      'finalPrice': finalPrice,
      'imageUrl': imageUrl,
      'description': description,
      'isAvailable': isAvailable,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        categoryId,
        price,
        discount,
        finalPrice,
        imageUrl,
        description,
        isAvailable,
        createdAt
      ];
}

// data/models/order_model.dart
class OrderModel extends Equatable {
  final String id;
  final String userId;
  final List<OrderProductModel> products;
  final double totalPrice;
  final String status;
  final DateTime? deliveryTime;
  final AddressModel address;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.products,
    required this.totalPrice,
    required this.status,
    this.deliveryTime,
    required this.address,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      products: (map['products'] as List<dynamic>?)
              ?.map((e) => OrderProductModel.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      deliveryTime: map['deliveryTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deliveryTime'])
          : null,
      address: AddressModel.fromMap(map['address'] ?? {}),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'products': products.map((e) => e.toMap()).toList(),
      'totalPrice': totalPrice,
      'status': status,
      'deliveryTime': deliveryTime?.millisecondsSinceEpoch,
      'address': address.toMap(),
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props =>
      [id, userId, products, totalPrice, status, deliveryTime, address, createdAt];
}

class OrderProductModel extends Equatable {
  final String productId;
  final int quantity;
  final double price;
  final double discount;
  final double finalPrice;

  const OrderProductModel({
    required this.productId,
    required this.quantity,
    required this.price,
    required this.discount,
    required this.finalPrice,
  });

  factory OrderProductModel.fromMap(Map<String, dynamic> map) {
    return OrderProductModel(
      productId: map['productId'] ?? '',
      quantity: map['quantity'] ?? 1,
      price: (map['price'] ?? 0.0).toDouble(),
      discount: (map['discount'] ?? 0.0).toDouble(),
      finalPrice: (map['finalPrice'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'quantity': quantity,
      'price': price,
      'discount': discount,
      'finalPrice': finalPrice,
    };
  }

  @override
  List<Object?> get props => [productId, quantity, price, discount, finalPrice];
}

// data/models/cart_item_model.dart
class CartItemModel extends Equatable {
  final ProductModel product;
  final int quantity;
  final String? notes;

  const CartItemModel({
    required this.product,
    required this.quantity,
    this.notes,
  });

  double get totalPrice => product.finalPrice * quantity;

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    final productMap = map['product'] as Map<String, dynamic>?;
    if (productMap == null) {
      throw Exception('Product data is missing in cart item');
    }
    // Extract product ID - it might be in the map or we need to get it from somewhere
    final productId = productMap['id'] as String? ?? '';
    
    return CartItemModel(
      product: ProductModel.fromMap(productMap, productId),
      quantity: map['quantity'] ?? 1,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    final productMap = product.toMap();
    productMap['id'] = product.id; // Ensure ID is included in the map
    return {
      'product': productMap,
      'quantity': quantity,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [product, quantity, notes];
}
