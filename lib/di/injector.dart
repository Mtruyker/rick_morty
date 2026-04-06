import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_constants.dart';
import '../data/data_sources/local/characters_local_data_source.dart';
import '../data/data_sources/remote/characters_remote_data_source.dart';
import '../data/repositories/characters_repository_impl.dart';
import '../domain/repositories/characters_repository.dart';
import '../presentation/controllers/characters_controller.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<CharactersController>()) {
    return;
  }

  await Hive.initFlutter();

  final cacheBox = await Hive.openBox<dynamic>(AppConstants.charactersBoxName);
  final favoritesBox = await Hive.openBox<dynamic>(
    AppConstants.favoritesBoxName,
  );

  getIt
    ..registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ),
    )
    ..registerLazySingleton<CharactersRemoteDataSource>(
      () => CharactersRemoteDataSource(getIt<Dio>()),
    )
    ..registerSingleton<CharactersLocalDataSource>(
      CharactersLocalDataSource(cacheBox: cacheBox, favoritesBox: favoritesBox),
    )
    ..registerLazySingleton<CharactersRepository>(
      () => CharactersRepositoryImpl(
        remoteDataSource: getIt<CharactersRemoteDataSource>(),
        localDataSource: getIt<CharactersLocalDataSource>(),
      ),
    )
    ..registerFactory<CharactersController>(
      () => CharactersController(repository: getIt<CharactersRepository>()),
    );
}
