/// A functional Either type for handling success and failure cases
/// Left represents failure, Right represents success
sealed class Either<L, R> {
  const Either();

  /// Creates a Left value (failure)
  const factory Either.left(L value) = Left;

  /// Creates a Right value (success)
  const factory Either.right(R value) = Right;

  /// Fold the Either into a single value
  T fold<T>(T Function(L) leftFn, T Function(R) rightFn);

  /// Check if this is a Right value
  bool get isRight => this is Right<L, R>;

  /// Check if this is a Left value
  bool get isLeft => this is Left<L, R>;

  /// Get the right value or null
  R? get rightOrNull => isRight ? (this as Right<L, R>).value : null;

  /// Get the left value or null
  L? get leftOrNull => isLeft ? (this as Left<L, R>).value : null;
}

/// Left side of Either - represents failure
class Left<L, R> extends Either<L, R> {
  final L value;

  const Left(this.value);

  @override
  T fold<T>(T Function(L) leftFn, T Function(R) rightFn) => leftFn(value);
}

/// Right side of Either - represents success
class Right<L, R> extends Either<L, R> {
  final R value;

  const Right(this.value);

  @override
  T fold<T>(T Function(L) leftFn, T Function(R) rightFn) => rightFn(value);
}
