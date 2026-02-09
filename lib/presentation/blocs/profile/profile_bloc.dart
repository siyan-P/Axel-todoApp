import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:axel_todos_app/domain/usecases/get_profile.dart';
import 'package:axel_todos_app/domain/usecases/update_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfile _getProfile;
  final UpdateProfile _updateProfile;

  ProfileBloc({
    required GetProfile getProfile,
    required UpdateProfile updateProfile,
  }) : _getProfile = getProfile,
       _updateProfile = updateProfile,
       super(const ProfileState()) {
    on<ProfileLoad>(_onProfileLoad);
    on<ProfileUpdateField>(_onProfileUpdateField);
    on<ProfileSave>(_onProfileSave);
  }

  Future<void> _onProfileLoad(
    ProfileLoad event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final result = await _getProfile(event.userId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (user) => emit(
        state.copyWith(
          status: ProfileStatus.success,
          user: user,
          initialUser: user,
          completeness: user.completeness,
          hasUnsavedChanges: false,
        ),
      ),
    );
  }

  void _onProfileUpdateField(
    ProfileUpdateField event,
    Emitter<ProfileState> emit,
  ) {
    if (state.user == null) return;

    final updatedUser = state.user!.copyWith(
      name: event.name,
      bio: event.bio,
      phone: event.phone,
      imagePath: event.imagePath,
    );

    final hasChanges = updatedUser != state.initialUser;

    emit(
      state.copyWith(
        user: updatedUser,
        hasUnsavedChanges: hasChanges,
        completeness: updatedUser.completeness,
      ),
    );
  }

  Future<void> _onProfileSave(
    ProfileSave event,
    Emitter<ProfileState> emit,
  ) async {
    if (state.user == null) return;

    emit(state.copyWith(status: ProfileStatus.loading));
    final result = await _updateProfile(state.user!);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (user) => emit(
        state.copyWith(
          status: ProfileStatus.success,
          user: user,
          initialUser: user, // Reset initial state to current
          hasUnsavedChanges: false,
          completeness: user.completeness,
        ),
      ),
    );
  }
}
