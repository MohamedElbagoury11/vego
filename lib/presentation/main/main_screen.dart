import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fresh_veg_app/core/di/injection.dart';
import 'package:fresh_veg_app/data/repos/other_repo.dart';
import 'package:fresh_veg_app/presentation/cart/cart_screens.dart';
import 'package:fresh_veg_app/presentation/cubits/all_cubits.dart';
import 'package:fresh_veg_app/presentation/home/home_screen.dart';
import 'package:fresh_veg_app/presentation/screens/orders_and_profile_screens.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CartScreen(),
    const OrdersScreen(),
    const ProfileScreen(),
  ];

  CartCubit? _cartCubit;

  @override
  void initState() {
    super.initState();
    // Get userId and create CartCubit once in initState
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? '';
    if (userId.isNotEmpty) {
      _cartCubit = CartCubit(
        repository: getIt<CartRepository>(),
        userId: userId,
      );
      // Load cart from Firestore when MainScreen initializes
      _cartCubit!.loadCartFromFirestore();
    }
  }

  @override
  void dispose() {
    _cartCubit?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get userId from Firebase Auth
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? '';
    
    // If no user, show error or handle accordingly
    if (userId.isEmpty || _cartCubit == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please sign in to continue'),
        ),
      );
    }
    
    // Get existing cubits from app level or create new ones
    final categoryCubit = context.read<CategoryCubit>();
    final productCubit = context.read<ProductCubit>();
    
    return MultiBlocProvider(
      providers: [
        // Use existing CategoryCubit and ProductCubit from app level
        BlocProvider.value(value: categoryCubit),
        BlocProvider.value(value: productCubit),
        // Use the CartCubit created in initState
        BlocProvider.value(value: _cartCubit!),
        BlocProvider(
          create: (context) => getIt<OrderCubit>(),
        ),
      ],
      child: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF4CAF50),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}