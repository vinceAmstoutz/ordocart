/// Minimal glob matching for the exclusion patterns in the gate configuration.
///
/// Deliberately not a dependency: the patterns in use are limited to `*` and
/// `**`, and a hand-rolled twenty lines is easier to reason about than a
/// package whose semantics differ subtly from the analyzer's.
library;

/// Whether [path] matches [pattern], where `*` matches within one path segment
/// and `**` matches across segments.
bool matchesGlob(String path, String pattern) =>
    _compile(pattern).hasMatch(path);

/// Whether [path] matches any pattern in [patterns].
bool matchesAnyGlob(String path, Iterable<String> patterns) =>
    patterns.any((String pattern) => matchesGlob(path, pattern));

final Map<String, RegExp> _cache = <String, RegExp>{};

RegExp _compile(String pattern) => _cache.putIfAbsent(pattern, () {
      final StringBuffer out = StringBuffer('^');
      var i = 0;
      while (i < pattern.length) {
        final String char = pattern[i];
        if (char == '*') {
          final bool isDoubleStar =
              i + 1 < pattern.length && pattern[i + 1] == '*';
          if (isDoubleStar) {
            // `**/` should also match zero directories, so that `**/*.g.dart`
            // matches a generated file sitting at the root.
            final bool followedBySlash =
                i + 2 < pattern.length && pattern[i + 2] == '/';
            if (followedBySlash) {
              out.write('(?:.*/)?');
              i += 3;
            } else {
              out.write('.*');
              i += 2;
            }
          } else {
            out.write('[^/]*');
            i += 1;
          }
          continue;
        }
        out.write(RegExp.escape(char));
        i += 1;
      }
      out.write(r'$');
      return RegExp(out.toString());
    });
