part of 'settings_bloc.dart';

sealed class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object> get props => [];
}

final class SettingsInitial extends SettingsState {}

final class SettingsLoading extends SettingsState {}

final class SettingsSuccess extends SettingsState {
  final String message;
  const SettingsSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class SettingsFailure extends SettingsState {
  final String message;
  const SettingsFailure(this.message);

  @override
  List<Object> get props => [message];
}
