import 'package:blog_app/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:blog_app/core/secrets/app_secrets.dart';
import 'package:blog_app/core/network/connection_checker.dart';
import 'package:blog_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:blog_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:blog_app/features/auth/domain/repository/auth_repository.dart';
import 'package:blog_app/features/auth/domain/usecases/user_login.dart';
import 'package:blog_app/features/auth/domain/usecases/user_sign_up.dart';
import 'package:blog_app/core/usecase/current_user.dart';
import 'package:blog_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:blog_app/features/blog/data/datasources/blog_local_data_sources.dart';
import 'package:blog_app/features/blog/data/datasources/blog_remote_data_source.dart';
import 'package:blog_app/features/blog/data/repositories/blog_repository_impl.dart';
import 'package:blog_app/features/blog/data/repositories/usecases/get_all_blogs.dart';
import 'package:blog_app/features/blog/data/repositories/usecases/upload_blog.dart';
import 'package:blog_app/features/blog/domain/entities/repositories/blog_repository.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final servicelocator = GetIt.instance;

Future<void> initDependencies() async {
  _initAuth();
  _initBlog();
  final supabase = await Supabase.initialize(
    url: AppSecrets.supabaseUrl,
    publishableKey: AppSecrets.supabaseAnonKey,
  );

  Hive.init((await getApplicationDocumentsDirectory()).path);
  final blogsBox = await Hive.openBox('blogs');

  servicelocator.registerLazySingleton<Box>(() => blogsBox);
  servicelocator.registerLazySingleton(() => supabase.client);

  //core
  servicelocator.registerLazySingleton(() => AppUserCubit());
  servicelocator.registerFactory(() => InternetConnection());
  servicelocator.registerFactory<ConnectionChecker>(
    () => ConnectionCheckerImpl(
      internetConnection: servicelocator(),
    ),
  );
}

void _initAuth() {
  //Datasource
  servicelocator
    ..registerFactory<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(servicelocator<SupabaseClient>()),  
    )
..registerFactory<BlogLocalDataSource>(
  ()=>BlogLocalDataSourceImpl(servicelocator()),
)
    //Repository
    ..registerFactory<AuthRepository>(
      () => AuthRepositoryImpl(
        servicelocator<AuthRemoteDataSource>(),
        servicelocator<ConnectionChecker>(),
      ),
    )
    //UseCases
    ..registerFactory<UserSignUp>(() => UserSignUp(servicelocator()))
    ..registerFactory<UserLogin>(() => UserLogin(servicelocator()))
    ..registerFactory<CurrentUser>(() => CurrentUser(servicelocator()));
  //Bloc
  servicelocator.registerLazySingleton(
    () => AuthBloc(
      userSignUp: servicelocator(),
      userLogin: servicelocator(),
      currentUser: servicelocator(),
      appUserCubit: servicelocator(),
    ),
  );
}

void _initBlog() {
  //Datasource
  servicelocator
    ..registerFactory<BlogRemoteDataSource>(
      () => BlogRemoteDataSourceImpl(servicelocator()),
    )
    //Repository
    ..registerFactory<BlogRepository>(
      () => BlogRepositoryImpl(
        servicelocator<BlogRemoteDataSource>(),
        servicelocator<BlogLocalDataSource>(),
        servicelocator<ConnectionChecker>(),
      ),
    )
    //UseCases
    ..registerFactory<UploadBlog>(() => UploadBlog(servicelocator()))
    ..registerFactory(() => GetAllBlogs(servicelocator()))
    //Bloc
    ..registerLazySingleton<BlogBloc>(
      () =>
          BlogBloc(uploadBlog: servicelocator(), getAllBlogs: servicelocator()),
    );
}
