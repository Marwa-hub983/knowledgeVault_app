// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart'
    as _i640;
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart'
    as _i567;
import 'package:knowledge_vault_app/features/documents/domain/services/document_services.dart'
    as _i836;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i567.DocumentRepositories>(
      () => _i836.DocumentServices(),
    );
    gh.factory<_i640.DocumentsBloc>(
      () => _i640.DocumentsBloc(gh<_i567.DocumentRepositories>()),
    );
    return this;
  }
}
