part of 'profile_bloc.dart';

enum ProfileStatus { initial, loading, success, failure }

final class ProfileState extends Equatable {
  final ProfileStatus status;
  final User? user;
  final User? initialUser; // To check for unsaved changes
  final bool hasUnsavedChanges;
  final String? errorMessage;
  final double completeness;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.initialUser,
    this.hasUnsavedChanges = false,
    this.errorMessage,
    this.completeness = 0.0,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    User? user,
    User? initialUser,
    bool? hasUnsavedChanges,
    String? errorMessage,
    double? completeness,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      initialUser: initialUser ?? this.initialUser,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      errorMessage: errorMessage ?? this.errorMessage,
      completeness: completeness ?? this.completeness,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    initialUser,
    hasUnsavedChanges,
    errorMessage,
    completeness,
  ];
}
