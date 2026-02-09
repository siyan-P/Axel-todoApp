part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

final class ProfileLoad extends ProfileEvent {
  final String userId;
  const ProfileLoad(this.userId);

  @override
  List<Object> get props => [userId];
}

final class ProfileUpdateField extends ProfileEvent {
  final String? name;
  final String? bio;
  final String? phone;
  final String? imagePath;

  const ProfileUpdateField({this.name, this.bio, this.phone, this.imagePath});

  @override
  List<Object> get props =>
      [name ?? '', bio ?? '', phone ?? '', imagePath ?? ''].toList();
}

final class ProfileSave extends ProfileEvent {}
