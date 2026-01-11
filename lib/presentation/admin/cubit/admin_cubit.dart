import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fresh_veg_app/data/models/all_model.dart';

import 'package:fresh_veg_app/data/repos/other_repo.dart';


// States
abstract class AdminState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminCategoriesLoaded extends AdminState {
  final List<CategoryModel> categories;

  AdminCategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class AdminProductsLoaded extends AdminState {
  final List<ProductModel> products;

  AdminProductsLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class AdminOrdersLoaded extends AdminState {
  final List<OrderModel> orders;

  AdminOrdersLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

class AdminOperationSuccess extends AdminState {
  final String message;

  AdminOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminError extends AdminState {
  final String message;

  AdminError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class AdminCubit extends Cubit<AdminState> {
  final CategoryRepository _categoryRepository;
  final ProductRepository _productRepository;
  final OrderRepository _orderRepository;

  AdminCubit(
    this._categoryRepository,
    this._productRepository,
    this._orderRepository,
  ) : super(AdminInitial());

  void loadCategories() {
    emit(AdminLoading());
    _categoryRepository.getCategories().listen(
      (categories) => emit(AdminCategoriesLoaded(categories)),
      onError: (e) => emit(AdminError(e.toString())),
    );
  }

  void loadProducts() {
    emit(AdminLoading());
    _productRepository.getAllProductsForAdmin().listen(
      (products) => emit(AdminProductsLoaded(products)),
      onError: (e) => emit(AdminError(e.toString())),
    );
  }

  void loadOrders() {
    emit(AdminLoading());
    _orderRepository.getAllOrders().listen(
      (orders) => emit(AdminOrdersLoaded(orders)),
      onError: (e) => emit(AdminError(e.toString())),
    );
  }

  Future<void> addCategory(CategoryModel category) async {
    try {
      await _categoryRepository.addCategory(category);
      emit(AdminOperationSuccess('Category added successfully'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _categoryRepository.updateCategory(category);
      emit(AdminOperationSuccess('Category updated successfully'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _categoryRepository.deleteCategory(id);
      emit(AdminOperationSuccess('Category deleted successfully'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      await _productRepository.addProduct(product);
      emit(AdminOperationSuccess('Product added successfully'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    try {
      await _productRepository.updateProduct(product);
      emit(AdminOperationSuccess('Product updated successfully'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _productRepository.deleteProduct(id);
      emit(AdminOperationSuccess('Product deleted successfully'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _orderRepository.updateOrderStatus(orderId, status);
      emit(AdminOperationSuccess('Order status updated'));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }
}