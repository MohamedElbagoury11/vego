// presentation/home/cubit/category_cubit.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fresh_veg_app/data/models/all_model.dart';
import 'package:fresh_veg_app/data/repos/other_repo.dart';

abstract class CategoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final List<CategoryModel> categories;

  CategoryLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class CategoryError extends CategoryState {
  final String message;

  CategoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepository _repository;

  CategoryCubit(this._repository) : super(CategoryInitial());

  void loadCategories() {
    emit(CategoryLoading());
    _repository.getCategories().listen(
      (categories) => emit(CategoryLoaded(categories)),
      onError: (e) => emit(CategoryError(e.toString())),
    );
  }

  Future<void> searchCategories(String query) async {
    emit(CategoryLoading());
    try {
      final categories = await _repository.searchCategories(query);
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}

// presentation/home/cubit/product_cubit.dart


abstract class ProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;

  ProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _repository;

  ProductCubit(this._repository) : super(ProductInitial());

  void loadProducts() {
    emit(ProductLoading());
    _repository.getProducts().listen(
      (products) => emit(ProductLoaded(products)),
      onError: (e) => emit(ProductError(e.toString())),
    );
  }

  void loadProductsByCategory(String categoryId) {
    emit(ProductLoading());
    _repository.getProductsByCategory(categoryId).listen(
      (products) => emit(ProductLoaded(products)),
      onError: (e) => emit(ProductError(e.toString())),
    );
  }

  Future<void> searchProducts(String query) async {
    emit(ProductLoading());
    try {
      final products = await _repository.searchProducts(query);
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}

// presentation/cart/cubit/cart_cubit.dart


abstract class CartState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartUpdated extends CartState {
  final List<CartItemModel> items;
  final double totalPrice;
  final double totalDiscount;

  CartUpdated({
    required this.items,
    required this.totalPrice,
    required this.totalDiscount,
  });

  @override
  List<Object?> get props => [items, totalPrice, totalDiscount];
}

class CartCubit extends Cubit<CartState> {
  final CartRepository _repository;
  final String userId;

  CartCubit({required CartRepository repository, required this.userId})
      : _repository = repository,
        super(CartInitial());

  final List<CartItemModel> _items = [];

  Future<void> loadCartFromFirestore() async {
    emit(CartLoading());
    try {
      final remoteItems = await _repository.getCart(userId);
      _items
        ..clear()
        ..addAll(remoteItems);
      await _emitUpdated();
    } catch (e) {
      // Handle error silently or emit error state
      emit(CartInitial());
    }
  }

  Future<void> addItem(ProductModel product, {int quantity = 1, String? notes}) async {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex != -1) {
      _items[existingIndex] = CartItemModel(
        product: product,
        quantity: _items[existingIndex].quantity + quantity,
        notes: notes ?? _items[existingIndex].notes,
      );
    } else {
      _items.add(CartItemModel(product: product, quantity: quantity, notes: notes));
    }
    
    await _emitUpdated();
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = CartItemModel(
          product: _items[index].product,
          quantity: quantity,
          notes: _items[index].notes,
        );
      }
      await _emitUpdated();
    }
  }

  Future<void> removeItem(String productId) async {
    _items.removeWhere((item) => item.product.id == productId);
    await _emitUpdated();
  }

  Future<void> clearCart() async {
    _items.clear();
    await _repository.setCart(userId, _items);
    emit(CartInitial());
  }

  Future<void> _emitUpdated() async {
    try {
      await _repository.setCart(userId, _items);
      if (_items.isEmpty) {
        emit(CartInitial());
      } else {
        final totalPrice = _items.fold<double>(0, (sum, item) => sum + item.totalPrice);
        final totalDiscount = _items.fold<double>(
          0,
          (sum, item) => sum + (item.product.discount * item.quantity),
        );
        emit(CartUpdated(
          items: List.from(_items),
          totalPrice: totalPrice,
          totalDiscount: totalDiscount,
        ));
      }
    } catch (e) {
      // If Firestore update fails, still emit the updated state locally
      // User experience continues, and sync will happen on next operation
      if (_items.isEmpty) {
        emit(CartInitial());
      } else {
        final totalPrice = _items.fold<double>(0, (sum, item) => sum + item.totalPrice);
        final totalDiscount = _items.fold<double>(
          0,
          (sum, item) => sum + (item.product.discount * item.quantity),
        );
        emit(CartUpdated(
          items: List.from(_items),
          totalPrice: totalPrice,
          totalDiscount: totalDiscount,
        ));
      }
    }
  }

  List<CartItemModel> get items => List.from(_items);
}

// presentation/orders/cubit/order_cubit.dart


abstract class OrderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderLoaded extends OrderState {
  final List<OrderModel> orders;

  OrderLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

class OrderCreated extends OrderState {
  final String orderId;

  OrderCreated(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class OrderError extends OrderState {
  final String message;

  OrderError(this.message);

  @override
  List<Object?> get props => [message];
}

class OrderCubit extends Cubit<OrderState> {
  final OrderRepository _orderRepository;
  final UserRepository _userRepository;

  OrderCubit(this._orderRepository, this._userRepository) : super(OrderInitial());

  void loadUserOrders(String userId) {
    emit(OrderLoading());
    _orderRepository.getUserOrders(userId).listen(
      (orders) => emit(OrderLoaded(orders)),
      onError: (e) => emit(OrderError(e.toString())),
    );
  }

  Future<void> createOrder(OrderModel order) async {
    emit(OrderLoading());
    try {
      final orderId = await _orderRepository.createOrder(order);
      emit(OrderCreated(orderId));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}