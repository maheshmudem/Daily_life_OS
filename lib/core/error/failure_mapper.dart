import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../constants/string_constants.dart';
import '../monitoring/app_monitor.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Converts any thrown error into a domain [Failure].
///
/// Known exceptions keep their message; unknown errors are mapped to a generic
/// user-safe message so raw stack traces / SQL never reach the UI.
Failure mapExceptionToFailure(Object error) {
  final unwrapped = error is DioException && error.error != null
      ? error.error!
      : error;
  return switch (unwrapped) {
    CacheException(:final message) => CacheFailure(message: message),
    ValidationException(:final message, :final fieldErrors) =>
      ValidationFailure(message: message, fieldErrors: fieldErrors),
    NetworkException(:final message) => NetworkFailure(message: message),
    ServerException(:final message, :final code, :final statusCode) =>
      ServerFailure(message: message, code: code, statusCode: statusCode),
    _ => const CacheFailure(message: StringConstants.genericError),
  };
}

/// Runs a data-layer [action] and returns `Right(result)` or `Left(Failure)`.
///
/// This is the **single** place where repositories catch exceptions: data
/// sources throw, repositories call [guardRepositoryCall], and use cases /
/// BLoCs only ever see `Either<Failure, T>`. Unexpected errors are logged to
/// [AppMonitor] before being mapped, so nothing fails silently.
Future<Either<Failure, T>> guardRepositoryCall<T>(
  Future<T> Function() action, {
  String context = 'repository',
}) async {
  try {
    return Right(await action());
  } on CacheException catch (e) {
    return Left(mapExceptionToFailure(e));
  } on ValidationException catch (e) {
    return Left(mapExceptionToFailure(e));
  } on NetworkException catch (e) {
    return Left(mapExceptionToFailure(e));
  } on ServerException catch (e) {
    return Left(mapExceptionToFailure(e));
  } on DioException catch (e, stackTrace) {
    if (e.error is NetworkException || e.error is ServerException) {
      return Left(mapExceptionToFailure(e.error!));
    }
    AppMonitor.instance.recordError(e, stackTrace, source: context);
    return Left(mapExceptionToFailure(e));
  } catch (error, stackTrace) {
    AppMonitor.instance.recordError(error, stackTrace, source: context);
    return Left(mapExceptionToFailure(error));
  }
}
