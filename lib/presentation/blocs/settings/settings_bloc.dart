import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/usecases/clear_cache.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final ClearCache _clearCache;

  SettingsBloc({required ClearCache clearCache})
    : _clearCache = clearCache,
      super(SettingsInitial()) {
    on<SettingsClearCache>(_onSettingsClearCache);
  }

  Future<void> _onSettingsClearCache(
    SettingsClearCache event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());
    final result = await _clearCache(NoParams());
    result.fold(
      (failure) => emit(SettingsFailure(failure.message)),
      (_) => emit(const SettingsSuccess("Cache cleared successfully")),
    );
  }
}
