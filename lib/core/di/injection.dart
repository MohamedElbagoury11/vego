import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fresh_veg_app/core/config/cloudinary_config.dart';
import 'package:fresh_veg_app/data/repos/auth_repo.dart';
import 'package:fresh_veg_app/data/repos/other_repo.dart';
import 'package:fresh_veg_app/data/services/cloudinary_service.dart';
import 'package:fresh_veg_app/presentation/admin/cubit/admin_cubit.dart';
import 'package:fresh_veg_app/presentation/auth/cubit/auth_cubit.dart';
import 'package:fresh_veg_app/presentation/cubits/all_cubits.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Firebase
  getIt.registerLazySingleton(() => FirebaseAuth.instance);
  getIt.registerLazySingleton(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton(() => FirebaseStorage.instance);
  getIt.registerLazySingleton(() => GoogleSignIn());

  // Services
  getIt.registerLazySingleton(() => CloudinaryService(
        cloudName: CloudinaryConfig.cloudName,
        apiKey: CloudinaryConfig.apiKey,
        apiSecret: CloudinaryConfig.apiSecret,
        uploadPreset: CloudinaryConfig.uploadPreset,
      ));

  // Repositories
  getIt.registerLazySingleton(() => AuthRepository(
        getIt<FirebaseAuth>(),
        getIt<GoogleSignIn>(),
        getIt<FirebaseFirestore>(),
      ));
  getIt.registerLazySingleton(() => CategoryRepository(getIt<FirebaseFirestore>()));
  getIt.registerLazySingleton(() => ProductRepository(getIt<FirebaseFirestore>()));
  getIt.registerLazySingleton(() => OrderRepository(getIt<FirebaseFirestore>()));
  getIt.registerLazySingleton(() => UserRepository(getIt<FirebaseFirestore>()));
  getIt.registerLazySingleton(() => CartRepository(getIt<FirebaseFirestore>()));

  // Cubits
  getIt.registerFactory(() => AuthCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => CategoryCubit(getIt<CategoryRepository>()));
  getIt.registerFactory(() => ProductCubit(getIt<ProductRepository>()));
  // CartCubit will be created dynamically with userId from Firebase Auth
  getIt.registerFactory(() => OrderCubit(getIt<OrderRepository>(), getIt<UserRepository>()));
  getIt.registerFactory(() => AdminCubit(
        getIt<CategoryRepository>(),
        getIt<ProductRepository>(),
        getIt<OrderRepository>(),
      ));
}