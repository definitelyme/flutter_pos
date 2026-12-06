extension DynamicX on dynamic {
  bool get isNull => this == null;

  R let<R>(R Function(dynamic it) func) {
    if (this != null) return func(this);
    return this as R;
  }

  R also<R>(R Function(dynamic it) func) {
    return func(this);
  }
}

extension FunctionObjX<T> on T {
  R let<R>(R Function(T it) func) {
    if (this != null) return func(this);
    return this as R;
  }

  R also<R>(R Function(T it) func) {
    return func(this);
  }
}

/// This allows a value of type T or T?
/// to be treated as a value of type T?.
///
/// We use this so that APIs that have become
/// non-nullable can still be used with `!` and `?`
/// to support older versions of the API as well.
T? ambiguate<T>(T? value) => value;
