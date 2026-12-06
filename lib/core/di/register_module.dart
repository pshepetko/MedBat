import 'package:dio/dio.dart';
import 'package:medbat/core/a2a/a2a_client_factory.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';
import 'package:medbat/core/data/local/app_database.dart';
import 'package:medbat/core/services/biometric_auth_service.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegator_factory.dart';
import 'package:medbat/features/agent_delegation/data/sync_a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_fhir_mapper.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_bloc.dart';
import 'package:medbat/features/sync/domain/repository/sync_repository.dart';

// import 'package:medbat/features/user/data/data_source/local/user_local_data_source.dart';
import 'package:medbat/features/user/data/data_source/remote/user_remote_data_source.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  @lazySingleton
  Dio get dio => Dio();

  @lazySingleton
  AppDatabase get appDatabase => AppDatabase();

  @lazySingleton
  UserRemoteDataSource get userRemoteDataSource => MockUserRemoteDataSource();

  // UserLocalDataSource is automatically registered via @Injectable annotation

  @lazySingleton
  BiometricAuthService get biometricAuthService => BiometricAuthService();

  // A2A delegation foundation. The secret resolver is backed by
  // flutter_secure_storage and fails closed when a secret is missing or the
  // store is unavailable.
  @lazySingleton
  SecureStorageA2ASecretResolver get secureStorageA2ASecretResolver =>
      SecureStorageA2ASecretResolver();

  @lazySingleton
  A2ASecretResolver a2aSecretResolver(
    SecureStorageA2ASecretResolver secureStorageA2ASecretResolver,
  ) =>
      secureStorageA2ASecretResolver;

  @lazySingleton
  A2AClientFactory a2aClientFactory(
    Dio dio,
    A2ASecretResolver a2aSecretResolver,
  ) =>
      DefaultA2AClientFactory(dio, a2aSecretResolver);

  @lazySingleton
  A2ADelegationSettingsRepository a2aDelegationSettingsRepository(
    SharedPreferences prefs,
    SecureStorageA2ASecretResolver secureStorageA2ASecretResolver,
  ) =>
      SharedPrefsA2ADelegationSettingsRepository(
        prefs,
        secureStorageA2ASecretResolver,
      );

  @lazySingleton
  A2APollingPolicy get a2aPollingPolicy =>
      const A2APollingPolicy();

  @lazySingleton
  A2ADelegatorFactory a2aDelegatorFactory(
    A2AClientFactory a2aClientFactory,
  ) =>
      DefaultA2ADelegatorFactory(a2aClientFactory);

  @lazySingleton
  A2AReviewRepository a2aReviewRepository(
    SyncRepository syncRepository,
  ) =>
      SyncA2AReviewRepository(
        syncRepository,
        mapper: const A2AFhirMapper(),
      );

  A2ADelegationBloc a2aDelegationBloc(
    A2ADelegationSettingsRepository settingsRepository,
    A2ADelegatorFactory delegatorFactory,
    A2AReviewRepository reviewRepository,
    A2APollingPolicy pollingPolicy,
  ) =>
      A2ADelegationBloc(
        settingsRepository,
        delegatorFactory,
        reviewRepository,
        pollingPolicy,
      );
}
