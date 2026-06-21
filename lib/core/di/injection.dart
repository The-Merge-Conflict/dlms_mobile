import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../storage/preferences.dart';
import '../storage/secure_storage.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/sources/auth_api.dart';
import '../../features/auth/domain/repositories/i_auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/items/data/repositories/item_repository_impl.dart';
import '../../features/items/data/sources/item_api.dart';
import '../../features/items/domain/repositories/i_item_repository.dart';
import '../../features/item_sets/data/repositories/item_set_repository_impl.dart';
import '../../features/item_sets/data/sources/item_set_api.dart';
import '../../features/item_sets/domain/repositories/i_item_set_repository.dart';
import '../../features/media/data/repositories/media_repository_impl.dart';
import '../../features/media/data/sources/media_api.dart';
import '../../features/media/domain/repositories/i_media_repository.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External / core singletons
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  sl.registerSingleton<FlutterSecureStorage>(
    const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );

  sl.registerLazySingleton<SecureStorage>(
      () => SecureStorage(sl<FlutterSecureStorage>()));
  sl.registerLazySingleton<AppPreferences>(
      () => AppPreferences(sl<SharedPreferences>()));

  // Network client (with session-expiry hook wired after auth bloc exists)
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: sl<SecureStorage>(),
      onSessionExpired: () async {
        if (sl.isRegistered<AuthBloc>()) {
          sl<AuthBloc>().add(const AuthLogoutRequested());
        }
      },
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthApi>(() => AuthApi(sl<ApiClient>()));
  sl.registerLazySingleton<ItemApi>(() => ItemApi(sl<ApiClient>()));
  sl.registerLazySingleton<ItemSetApi>(() => ItemSetApi(sl<ApiClient>()));
  sl.registerLazySingleton<MediaApi>(() => MediaApi(sl<ApiClient>()));

  // Repositories
  sl.registerLazySingleton<IAuthRepository>(
    () => AuthRepositoryImpl(
      api: sl<AuthApi>(),
      secureStorage: sl<SecureStorage>(),
    ),
  );
  sl.registerLazySingleton<IItemRepository>(
      () => ItemRepositoryImpl(sl<ItemApi>()));
  sl.registerLazySingleton<IItemSetRepository>(
      () => ItemSetRepositoryImpl(sl<ItemSetApi>()));
  sl.registerLazySingleton<IMediaRepository>(
      () => MediaRepositoryImpl(sl<MediaApi>()));

  // Global blocs
  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(sl<IAuthRepository>()));
}
