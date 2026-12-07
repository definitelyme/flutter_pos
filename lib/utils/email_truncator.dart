/// Shortens [email] so that [measure] says it fits in [maxWidth].
///
/// The part from the `@` on is always kept whole. When the email is too wide, the
/// middle of the part before `@` is replaced with `***`, keeping about two thirds of
/// the remaining characters at the start and one third at the end, and the longest
/// version that fits is returned. Text without `@` has its middle cut the same way.
///
/// When not even one character before `@` fits, the shortest version is returned if it
/// is narrower than [email], otherwise [email] itself, so callers should still clip
/// the text (for example with an ellipsis).
String truncateEmailToFit(String email, {required double maxWidth, required double Function(String text) measure}) {
  if (measure(email) <= maxWidth) return email;

  final at = email.indexOf('@');
  final local = at < 0 ? email : email.substring(0, at);
  final domain = at < 0 ? '' : email.substring(at);
  if (local.length < 2) return email;

  String shortened(int kept) {
    final start = (kept * 2 / 3).ceil();
    return '${local.substring(0, start)}***${local.substring(local.length - (kept - start))}$domain';
  }

  for (var kept = local.length - 1; kept >= 1; kept--) {
    final candidate = shortened(kept);
    if (measure(candidate) <= maxWidth) return candidate;
  }

  final shortest = shortened(1);
  return measure(shortest) < measure(email) ? shortest : email;
}
