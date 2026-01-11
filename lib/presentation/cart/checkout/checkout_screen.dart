import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fresh_veg_app/core/di/injection.dart';
import 'package:fresh_veg_app/data/models/all_model.dart';
import 'package:fresh_veg_app/presentation/auth/cubit/auth_cubit.dart';
import 'package:fresh_veg_app/presentation/cubits/all_cubits.dart';
import 'package:geolocator/geolocator.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressController = TextEditingController();
  Position? _currentPosition;
  bool _useCurrentLocation = false;
  bool _isLoadingLocation = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
        _useCurrentLocation = true;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrderCubit>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
        ),
        body: BlocListener<OrderCubit, OrderState>(
          listener: (context, state) async {
            if (state is OrderCreated) {
              await context.read<CartCubit>().clearCart();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Order placed successfully!'),
                    backgroundColor: Color(0xFF4CAF50),
                  ),
                );
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            } else if (state is OrderError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delivery Address',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Current Location Option
                Card(
                  child: CheckboxListTile(
                    title: const Text('Use Current Location'),
                    subtitle: _currentPosition != null
                        ? Text(
                            'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}, Lng: ${_currentPosition!.longitude.toStringAsFixed(6)}')
                        : null,
                    value: _useCurrentLocation,
                    onChanged: (value) {
                      if (value == true) {
                        _getCurrentLocation();
                      } else {
                        setState(() {
                          _useCurrentLocation = false;
                          _currentPosition = null;
                        });
                      }
                    },
                    secondary: _isLoadingLocation
                        ? const CircularProgressIndicator()
                        : const Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 16),

                // Manual Address Input
                TextField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Address Details',
                    hintText: 'Enter your delivery address',
                    prefixIcon: Icon(Icons.location_city),
                  ),
                  maxLines: 3,
                  enabled: !_useCurrentLocation,
                ),
                const SizedBox(height: 24),

                // Order Summary
                BlocBuilder<CartCubit, CartState>(
                  builder: (context, cartState) {
                    if (cartState is! CartUpdated) {
                      return const SizedBox();
                    }

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Summary',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 24),
                            ...cartState.items.map((item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${item.product.name} x${item.quantity}',
                                        ),
                                      ),
                                      Text(
                                        '\$${item.totalPrice.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                            const Divider(height: 24),
                            if (cartState.totalDiscount > 0) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Discount'),
                                  Text(
                                    '-\$${cartState.totalDiscount.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\$${cartState.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4CAF50),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Delivery Info
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.access_time, color: Color(0xFF4CAF50)),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Estimated delivery: 30 minutes after confirmation',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Place Order Button
                BlocBuilder<OrderCubit, OrderState>(
                  builder: (context, orderState) {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: orderState is OrderLoading
                            ? null
                            : () => _placeOrder(context),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: orderState is OrderLoading
                            ? const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white))
                            : const Text(
                                'Place Order',
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _placeOrder(BuildContext context) {
    final cartState = context.read<CartCubit>().state;
    if (cartState is! CartUpdated) return;

    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to place order')),
      );
      return;
    }

    // Validate address
    if (!_useCurrentLocation && _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide delivery address')),
      );
      return;
    }

    if (_useCurrentLocation && _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enable location')),
      );
      return;
    }

    // Create address
    final address = AddressModel(
      lat: _currentPosition?.latitude ?? 0.0,
      lng: _currentPosition?.longitude ?? 0.0,
      details: _useCurrentLocation
          ? 'Current Location'
          : _addressController.text,
      label: 'Delivery Address',
    );

    // Create order products
    final orderProducts = cartState.items
        .map((item) => OrderProductModel(
              productId: item.product.id,
              quantity: item.quantity,
              price: item.product.price,
              discount: item.product.discount,
              finalPrice: item.product.finalPrice,
            ))
        .toList();

    // Create order
    final order = OrderModel(
      id: '',
      userId: authState.user.id,
      products: orderProducts,
      totalPrice: cartState.totalPrice,
      status: 'pending',
      address: address,
      createdAt: DateTime.now(),
    );

    context.read<OrderCubit>().createOrder(order);
  }
}