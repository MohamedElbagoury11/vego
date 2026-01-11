// presentation/admin/categories_admin_screen.dart
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fresh_veg_app/core/di/injection.dart';
import 'package:fresh_veg_app/data/models/all_model.dart';
import 'package:fresh_veg_app/data/services/cloudinary_service.dart';
import 'package:fresh_veg_app/presentation/admin/cubit/admin_cubit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;

class CategoriesAdminScreen extends StatefulWidget {
  const CategoriesAdminScreen({super.key});

  @override
  State<CategoriesAdminScreen> createState() => _CategoriesAdminScreenState();
}

class _CategoriesAdminScreenState extends State<CategoriesAdminScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminCubit>().loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state is AdminOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF4CAF50),
              ),
            );
            context.read<AdminCubit>().loadCategories();
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is AdminLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AdminCategoriesLoaded) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.categories.length,
              itemBuilder: (context, index) {
                final category = state.categories[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: category.imageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: category.imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Icon(
                                  Icons.category,
                                  color: Color(0xFF4CAF50),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(
                                  Icons.category,
                                  color: Color(0xFF4CAF50),
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.category,
                              color: Color(0xFF4CAF50),
                            ),
                    ),
                    title: Text(
                      category.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showCategoryDialog(context, category),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteCategory(context, category.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(context, null),
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCategoryDialog(BuildContext context, CategoryModel? category) {
    final nameController = TextEditingController(text: category?.name ?? '');
    final imageUrlController = TextEditingController(text: category?.imageUrl ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(category == null ? 'Add Category' : 'Edit Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: imageUrlController,
              decoration: const InputDecoration(
                labelText: 'Image URL',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final newCategory = CategoryModel(
                  id: category?.id ?? '',
                  name: nameController.text,
                  imageUrl: imageUrlController.text,
                  createdAt: category?.createdAt ?? DateTime.now(),
                );

                if (category == null) {
                  context.read<AdminCubit>().addCategory(newCategory);
                } else {
                  context.read<AdminCubit>().updateCategory(newCategory);
                }
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteCategory(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Category'),
        content: const Text('Are you sure you want to delete this category?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AdminCubit>().deleteCategory(id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// presentation/admin/products_admin_screen.dart


class ProductsAdminScreen extends StatefulWidget {
  const ProductsAdminScreen({super.key});

  @override
  State<ProductsAdminScreen> createState() => _ProductsAdminScreenState();
}

class _ProductsAdminScreenState extends State<ProductsAdminScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminCubit>().loadProducts();
  }

  // Helper method to build product image (handles both local files and network URLs)
  Widget _buildProductImage(String imageUrl) {
    // Check if imageUrl is a local file path (starts with '/' or contains path separator)
    if (imageUrl.startsWith('/') || imageUrl.contains(path.separator)) {
      final file = File(imageUrl);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.image,
            color: Color(0xFF4CAF50),
          ),
        );
      } else {
        return const Icon(
          Icons.image,
          color: Color(0xFF4CAF50),
        );
      }
    } else {
      // Network URL - use CachedNetworkImage
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Icon(
          Icons.image,
          color: Color(0xFF4CAF50),
        ),
        errorWidget: (context, url, error) => const Icon(
          Icons.image,
          color: Color(0xFF4CAF50),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state is AdminOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF4CAF50),
              ),
            );
            context.read<AdminCubit>().loadProducts();
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is AdminLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AdminProductsLoaded) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: product.imageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: _buildProductImage(product.imageUrl),
                            )
                          : const Icon(
                              Icons.image,
                              color: Color(0xFF4CAF50),
                            ),
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '\$${product.finalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(color: Color(0xFF4CAF50)),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: product.isAvailable,
                          onChanged: (value) {
                            final updatedProduct = ProductModel(
                              id: product.id,
                              name: product.name,
                              categoryId: product.categoryId,
                              price: product.price,
                              discount: product.discount,
                              finalPrice: product.finalPrice,
                              imageUrl: product.imageUrl,
                              description: product.description,
                              isAvailable: value ?? true,
                              createdAt: product.createdAt,
                            );
                            context.read<AdminCubit>().updateProduct(updatedProduct);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showProductDialog(context, product),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteProduct(context, product.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(context, null),
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showProductDialog(BuildContext context, ProductModel? product) async {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
        text: product?.price.toString() ?? '');
    final discountController = TextEditingController(
        text: product?.discount.toString() ?? '0');
    final descController = TextEditingController(text: product?.description ?? '');
    
    // Load categories when dialog opens
    context.read<AdminCubit>().loadCategories();

    // Initialize selected category ID and image
    String? selectedCategoryId = product?.categoryId;
    File? selectedImageFile;
    String cloudinaryImageUrl = product?.imageUrl ?? '';
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => BlocBuilder<AdminCubit, AdminState>(
        builder: (context, cubitState) {
          List<CategoryModel> availableCategories = [];
          if (cubitState is AdminCategoriesLoaded) {
            availableCategories = cubitState.categories;
          }
          
          // If categories are not loaded yet, show loading indicator
          if (availableCategories.isEmpty && cubitState is! AdminLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<AdminCubit>().loadCategories();
            });
          }
          
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              // Function to pick image from gallery or camera and upload to Cloudinary
              Future<void> _pickImage(ImageSource source) async {
                try {
                  setDialogState(() {
                    isUploading = true;
                  });

                  final ImagePicker picker = ImagePicker();
                  final XFile? pickedFile = await picker.pickImage(
                    source: source,
                    imageQuality: 85,
                    maxWidth: 1024,
                    maxHeight: 1024,
                  );

                  if (pickedFile != null) {
                    final imageFile = File(pickedFile.path);
                    
                    // Upload to Cloudinary
                    final cloudinaryService = getIt<CloudinaryService>();
                    final uploadedUrl = await cloudinaryService.uploadImage(
                      imageFile,
                      folder: 'products',
                    );
                    
                    setDialogState(() {
                      selectedImageFile = imageFile;
                      cloudinaryImageUrl = uploadedUrl;
                      isUploading = false;
                    });

                    if (dialogContext.mounted) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('Image uploaded successfully!'),
                          backgroundColor: Color(0xFF4CAF50),
                        ),
                      );
                    }
                  } else {
                    setDialogState(() {
                      isUploading = false;
                    });
                  }
                } catch (e) {
                  setDialogState(() {
                    isUploading = false;
                  });
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text('Error uploading image: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }

              return AlertDialog(
                title: Text(product == null ? 'Add Product' : 'Edit Product'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Product Image Preview and Picker
                      Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: isUploading
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(height: 8),
                                    Text('Uploading image...'),
                                  ],
                                ),
                              )
                            : selectedImageFile != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      selectedImageFile!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Center(
                                          child: Icon(Icons.error, color: Colors.red),
                                        );
                                      },
                                    ),
                                  )
                                : cloudinaryImageUrl.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: CachedNetworkImage(
                                          imageUrl: cloudinaryImageUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) => const Center(
                                            child: Icon(Icons.error, color: Colors.red),
                                          ),
                                        ),
                                      )
                                    : const Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.image, size: 48, color: Colors.grey),
                                            SizedBox(height: 8),
                                            Text('No image selected', style: TextStyle(color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                      ),
                      const SizedBox(height: 12),
                      // Image Picker Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Gallery'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4CAF50),
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Camera'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4CAF50),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      if (selectedImageFile != null || cloudinaryImageUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextButton.icon(
                            onPressed: () {
                              setDialogState(() {
                                selectedImageFile = null;
                                cloudinaryImageUrl = '';
                              });
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
                            label: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                          ),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: discountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Discount',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Category Dropdown
                      availableCategories.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : DropdownButtonFormField<String>(
                              value: selectedCategoryId?.isNotEmpty == true
                                  ? selectedCategoryId
                                  : null,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(),
                              ),
                              items: availableCategories.map((category) {
                                return DropdownMenuItem<String>(
                                  value: category.id,
                                  child: Text(category.name),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedCategoryId = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select a category';
                                }
                                return null;
                              },
                            ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty &&
                          priceController.text.isNotEmpty &&
                          selectedCategoryId != null &&
                          selectedCategoryId!.isNotEmpty) {
                        final price = double.tryParse(priceController.text) ?? 0;
                        final discount = double.tryParse(discountController.text) ?? 0;

                        final newProduct = ProductModel(
                          id: product?.id ?? '',
                          name: nameController.text,
                          categoryId: selectedCategoryId!,
                          price: price,
                          discount: discount,
                          finalPrice: price - discount,
                          imageUrl: cloudinaryImageUrl,
                          description: descController.text,
                          isAvailable: product?.isAvailable ?? true,
                          createdAt: product?.createdAt ?? DateTime.now(),
                        );

                        if (product == null) {
                          context.read<AdminCubit>().addProduct(newProduct);
                        } else {
                          context.read<AdminCubit>().updateProduct(newProduct);
                        }
                        Navigator.pop(dialogContext);
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _deleteProduct(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AdminCubit>().deleteProduct(id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// presentation/admin/orders_admin_screen.dart


class OrdersAdminScreen extends StatefulWidget {
  const OrdersAdminScreen({super.key});

  @override
  State<OrdersAdminScreen> createState() => _OrdersAdminScreenState();
}

class _OrdersAdminScreenState extends State<OrdersAdminScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminCubit>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminCubit, AdminState>(
      listener: (context, state) {
        if (state is AdminOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: const Color(0xFF4CAF50),
            ),
          );
          context.read<AdminCubit>().loadOrders();
        } else if (state is AdminError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        if (state is AdminLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AdminOrdersLoaded) {
          if (state.orders.isEmpty) {
            return const Center(
              child: Text('No orders yet'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.orders.length,
            itemBuilder: (context, index) {
              final order = state.orders[index];
              return _buildOrderCard(context, order);
            },
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '\$${order.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF4CAF50),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              dateFormat.format(order.createdAt),
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text('Address: ${order.address.details}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: order.status,
                    isExpanded: true,
                    items: ['pending', 'confirmed', 'delivered']
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.toUpperCase()),
                            ))
                        .toList(),
                    onChanged: (newStatus) {
                      if (newStatus != null) {
                        context
                            .read<AdminCubit>()
                            .updateOrderStatus(order.id, newStatus);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}