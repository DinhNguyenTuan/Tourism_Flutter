import 'package:dartz/dartz.dart';

import '../error/failures.dart';

/// Base class cho táº¥t cáº£ UseCase
/// [Type] - kiá»ƒu return value
/// [Params] - kiá»ƒu input parameters
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// DÃ¹ng cho cÃ¡c UseCase khÃ´ng cáº§n tham sá»‘
class NoParams {
  const NoParams();
}