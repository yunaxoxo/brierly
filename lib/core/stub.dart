/// Running a hand-written piece that may not exist yet. Finished.
library;

/// A value, and whether it came from the real code or from labelled sample data.
class Outcome<T> {
  const Outcome(this.value, {this.missing});

  final T value;

  /// The stub that was not built, if [value] is a fallback.
  final String? missing;

  bool get isSample => missing != null;
}

/// Call [run]; if it throws [UnimplementedError], return [fallback] labelled with the stub's name.
/// Any other error propagates: a bug is not a missing piece.
Outcome<T> attempt<T>(T Function() run, T Function() fallback) {
  try {
    return Outcome(run());
  } on UnimplementedError catch (e) {
    return Outcome(fallback(), missing: e.message ?? 'a stub');
  }
}
