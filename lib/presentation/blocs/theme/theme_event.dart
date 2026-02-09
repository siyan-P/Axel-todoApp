part of 'theme_bloc.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object> get props => [];
}

final class ThemeChanged extends ThemeEvent {
  final ThemeData themeData;

  const ThemeChanged(this.themeData);

  @override
  List<Object> get props => [themeData];
}
