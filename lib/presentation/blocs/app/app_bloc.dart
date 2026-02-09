import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/usecases/get_current_user.dart';
import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final GetCurrentUser _getCurrentUser;

  AppBloc({required GetCurrentUser getCurrentUser})
    : _getCurrentUser = getCurrentUser,
      super(AppInitial()) {
    on<AppStarted>(_onAppStarted);
  }

  void _onAppStarted(AppStarted event, Emitter<AppState> emit) async {
    // Simulate initialization delay
    await Future.delayed(const Duration(seconds: 2));

    final result = await _getCurrentUser(NoParams());

    result.fold(
      (failure) => emit(AppUnauthenticated()),
      (user) => emit(AppAuthenticated(user)),
    );
  }
}
