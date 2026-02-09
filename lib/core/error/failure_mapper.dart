import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/presentation/blocs/auth/auth_bloc.dart';

class FailureMapper {
  static String mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message ?? 'Server error occurred. Please try again.';
    } else if (failure is CacheFailure) {
      return failure.message ?? 'Cache error occurred.';
    } else if (failure is AuthFailure) {
      return failure.message ?? 'Authentication failed.';
    } else if (failure is DatabaseFailure) {
      return failure.message ?? 'Database error occurred.';
    }
    return 'Unexpected error occurred.';
  }
}
