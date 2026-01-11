import 'package:cloudinary_flutter/cloudinary_context.dart';
import 'package:cloudinary_flutter/cloudinary_object.dart';
import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fresh_veg_app/core/di/injection.dart';
import 'package:fresh_veg_app/presentation/admin/cubit/admin_cubit.dart';
import 'package:fresh_veg_app/presentation/auth/cubit/auth_cubit.dart';
import 'package:fresh_veg_app/presentation/cubits/all_cubits.dart';
import 'package:fresh_veg_app/presentation/screens/splash_login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
 CloudinaryObject.fromCloudName(cloudName: "dnss2fusa",);
      
  setupDependencies();
  runApp(const FreshVegApp());
}

class FreshVegApp extends StatelessWidget {
  const FreshVegApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<AuthCubit>()..checkAuthStatus(),

        ),
        BlocProvider(
          create: (context) => getIt<CartCubit>()..loadCartFromFirestore(),
        ),
        BlocProvider(
          create: (context) => getIt<AdminCubit>()..loadCategories()..loadProducts()..loadOrders(),
         
        ),
        BlocProvider(
          create: (context) => getIt<CategoryCubit>()..loadCategories(),
        ),
        BlocProvider(
          create: (context) => getIt<ProductCubit>()..loadProducts(),
        ),
        // CartCubit will be created in MainScreen with userId from Firebase Auth
      ],
     // create: (context) => getIt<AuthCubit>()..checkAuthStatus(),
      child: MaterialApp(
        title: 'Vego',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          primaryColor: const Color(0xFF4CAF50),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF4CAF50),
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}