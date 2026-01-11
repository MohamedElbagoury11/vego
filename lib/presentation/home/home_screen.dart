import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fresh_veg_app/presentation/cubits/all_cubits.dart';
import 'package:fresh_veg_app/presentation/product/product_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _adsPageController = PageController();
  String _searchQuery = '';
  Timer? _adsTimer;
  int _currentAdsIndex = 0;
  int _lastAdsCount = 0;

  @override
  void initState() {
    super.initState();
    // Timer will be started when products are loaded
  }

  @override
  void dispose() {
    _searchController.dispose();
    _adsPageController.dispose();
    _adsTimer?.cancel();
    super.dispose();
  }

  void _startAdsTimer(int productCount) {
    _adsTimer?.cancel();
    if (productCount == 0 || !mounted) return;
    
    _adsTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted || !_adsPageController.hasClients) {
        timer.cancel();
        return;
      }
      
      final nextIndex = (_currentAdsIndex + 1) % productCount;
      _adsPageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      if (mounted) {
        setState(() {
          _currentAdsIndex = nextIndex;
        });
      }
    });
  }

  void _restartAdsTimer(int productCount) {
    _adsTimer?.cancel();
    if (mounted && productCount > 0) {
      _currentAdsIndex = 0;
      if (_adsPageController.hasClients) {
        _adsPageController.jumpToPage(0);
      }
      _startAdsTimer(productCount);
    }
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query;
    });

    if (query.isEmpty) {
      // Reset to show all products and categories
      context.read<ProductCubit>().loadProducts();
      context.read<CategoryCubit>().loadCategories();
    } else {
      // Perform search
      context.read<ProductCubit>().searchProducts(query);
      context.read<CategoryCubit>().searchCategories(query);
    }
  }

  // Helper method to build ads image (handles both local files and network URLs)
  Widget _buildAdsImage(String imageUrl) {
    // Check if imageUrl is a network URL (starts with http:// or https://)
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      // Network URL - use CachedNetworkImage
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) => Container(
          color: const Color(0xFFE8F5E9),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          color: const Color(0xFFE8F5E9),
          child: const Center(
            child: Icon(
              Icons.image,
              size: 64,
              color: Color(0xFF4CAF50),
            ),
          ),
        ),
      );
    } else {
      // Local file path - use Image.file
      try {
        final file = File(imageUrl);
        if (file.existsSync()) {
          return Image.file(
            file,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFFE8F5E9),
              child: const Center(
                child: Icon(
                  Icons.image,
                  size: 64,
                  color: Color(0xFF4CAF50),
                ),
              ),
            ),
          );
        } else {
          return Container(
            color: const Color(0xFFE8F5E9),
            child: const Center(
              child: Icon(
                Icons.image,
                size: 64,
                color: Color(0xFF4CAF50),
              ),
            ),
          );
        }
      } catch (e) {
        // If there's an error reading the file, show placeholder
        return Container(
          color: const Color(0xFFE8F5E9),
          child: const Center(
            child: Icon(
              Icons.image,
              size: 64,
              color: Color(0xFF4CAF50),
            ),
          ),
        );
      }
    }
  }

  // Helper method to build product image (handles both local files and network URLs)
  Widget _buildProductImage(String imageUrl) {
    // Check if imageUrl is a network URL (starts with http:// or https://)
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      // Network URL - use CachedNetworkImage
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) => Container(
          color: const Color(0xFFE8F5E9),
          child: const Center(
            child: Icon(
              Icons.image,
              size: 50,
              color: Color(0xFF4CAF50),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          color: const Color(0xFFE8F5E9),
          child: const Center(
            child: Icon(
              Icons.image,
              size: 50,
              color: Color(0xFF4CAF50),
            ),
          ),
        ),
      );
    } else {
      // Local file path - use Image.file
      try {
        final file = File(imageUrl);
        if (file.existsSync()) {
          return Image.file(
            file,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFFE8F5E9),
              child: const Center(
                child: Icon(
                  Icons.image,
                  size: 50,
                  color: Color(0xFF4CAF50),
                ),
              ),
            ),
          );
        } else {
          return Container(
            color: const Color(0xFFE8F5E9),
            child: const Center(
              child: Icon(
                Icons.image,
                size: 50,
                color: Color(0xFF4CAF50),
              ),
            ),
          );
        }
      } catch (e) {
        // If there's an error reading the file, show placeholder
        return Container(
          color: const Color(0xFFE8F5E9),
          child: const Center(
            child: Icon(
              Icons.image,
              size: 50,
              color: Color(0xFF4CAF50),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Image
            Container(
              width: double.infinity,
              height: 200,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
              ),
              child: ClipRRect(
                child: Image.asset(
                  'assets/images/logobrand.JPG',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFFE8F5E9),
                    child: const Center(
                      child: Icon(
                        Icons.image,
                        size: 64,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withOpacity(0.95),
                    ],
                  ),
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products or categories...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF4CAF50)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              _performSearch('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    _performSearch(value);
                  },
                  onSubmitted: (value) {
                    _performSearch(value);
                  },
                ),
              ),
            ),

            // Products Ads Carousel
            BlocBuilder<ProductCubit, ProductState>(
              builder: (context, state) {
                if (state is ProductLoaded && state.products.isNotEmpty) {
                  // Take first 5 products for ads
                  final adsProducts = state.products.take(5).toList();
                  final adsCount = adsProducts.length;
                  
                  // Start/restart timer when product count changes or timer not active
                  if (_lastAdsCount != adsCount) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        _restartAdsTimer(adsCount);
                        setState(() {
                          _lastAdsCount = adsCount;
                        });
                      }
                    });
                  } else if (_adsTimer == null || !_adsTimer!.isActive) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        _startAdsTimer(adsCount);
                      }
                    });
                  }
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _adsPageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentAdsIndex = index;
                            });
                          },
                          itemCount: adsProducts.length,
                          itemBuilder: (context, index) {
                            final product = adsProducts[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (newContext) => BlocProvider.value(
                                      value: context.read<CartCubit>(),
                                      child: ProductDetailScreen(
                                        product: product,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: const Color(0xFFE8F5E9),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      // Product Image Background
                                      product.imageUrl.isNotEmpty
                                          ? _buildAdsImage(product.imageUrl)
                                          : Container(
                                              color: const Color(0xFFE8F5E9),
                                              child: const Center(
                                                child: Icon(
                                                  Icons.image,
                                                  size: 64,
                                                  color: Color(0xFF4CAF50),
                                                ),
                                              ),
                                            ),
                                      // Gradient Overlay
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.6),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Product Info
                                      Positioned(
                                        bottom: 16,
                                        left: 16,
                                        right: 16,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              product.name,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                shadows: [
                                                  Shadow(
                                                    offset: Offset(0, 1),
                                                    blurRadius: 3,
                                                    color: Colors.black45,
                                                  ),
                                                ],
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                if (product.discount > 0) ...[
                                                  Text(
                                                    '\$EGP${product.price.toStringAsFixed(2)}',
                                                    style: TextStyle(
                                                      decoration: TextDecoration.lineThrough,
                                                      color: Colors.white.withOpacity(0.7),
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                ],
                                                Text(
                                                  '\$${product.finalPrice.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    color: Color(0xFF4CAF50),
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [
                                                      Shadow(
                                                        offset: Offset(0, 1),
                                                        blurRadius: 3,
                                                        color: Colors.black45,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // Page Indicators
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              adsProducts.length,
                              (index) => Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentAdsIndex == index
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            // Categories Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<CategoryCubit, CategoryState>(
                    builder: (context, state) {
                      if (state is CategoryLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is CategoryLoaded) {
                        return SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.categories.length,
                            itemBuilder: (context, index) {
                              final category = state.categories[index];
                              return GestureDetector(
                                onTap: () {
                                  // Clear search when category is selected
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                  context
                                      .read<ProductCubit>()
                                      .loadProductsByCategory(category.id);
                                },
                                child: Container(
                                  width: 100,
                                  margin: const EdgeInsets.only(right: 12),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8F5E9),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: category.imageUrl.isNotEmpty
                                              ? CachedNetworkImage(
                                                  imageUrl: category.imageUrl,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      const Icon(
                                                    Icons.category,
                                                    color: Color(0xFF4CAF50),
                                                  ),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          const Icon(
                                                    Icons.category,
                                                    color: Color(0xFF4CAF50),
                                                  ),
                                                )
                                              : const Icon(
                                                  Icons.category,
                                                  color: Color(0xFF4CAF50),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        category.name,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      } else if (state is CategoryError) {
                        return Text('Error: ${state.message}');
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),

            // Products Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Fresh Products',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<ProductCubit>().loadProducts();
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<ProductCubit, ProductState>(
                    builder: (context, state) {
                      if (state is ProductLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is ProductLoaded) {
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.75,
                          ),
                          itemCount: state.products.length,
                          itemBuilder: (context, index) {
                            final product = state.products[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (newContext) => BlocProvider.value(
                                      value: context.read<CartCubit>(),
                                      child: ProductDetailScreen(
                                        product: product,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Background Image
                                    product.imageUrl.isNotEmpty
                                        ? _buildProductImage(product.imageUrl)
                                        : Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE8F5E9),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Center(
                                              child: Icon(
                                                Icons.image,
                                                size: 50,
                                                color: Color(0xFF4CAF50),
                                              ),
                                            ),
                                          ),
                                    // Gradient Overlay at bottom for text readability
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.7),
                                            ],
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              product.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                shadows: [
                                                  Shadow(
                                                    offset: Offset(0, 1),
                                                    blurRadius: 3,
                                                    color: Colors.black45,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                if (product.discount > 0) ...[
                                                  Text(
                                                    '\$${product.price.toStringAsFixed(2)}',
                                                    style: TextStyle(
                                                      decoration: TextDecoration.lineThrough,
                                                      color: Colors.white.withOpacity(0.7),
                                                      fontSize: 11,
                                                      shadows: const [
                                                        Shadow(
                                                          offset: Offset(0, 1),
                                                          blurRadius: 2,
                                                          color: Colors.black45,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                ],
                                                Text(
                                                  '\$${product.finalPrice.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    color: Color(0xFF4CAF50),
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    shadows: [
                                                      Shadow(
                                                        offset: Offset(0, 1),
                                                        blurRadius: 3,
                                                        color: Colors.black45,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      } else if (state is ProductError) {
                        return Text('Error: ${state.message}');
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}