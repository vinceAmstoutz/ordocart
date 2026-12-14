import 'dart:io';

import 'package:architecture_guard/architecture_guard.dart';

/// Enforces `architecture.yaml` on the workspace in the current directory.
void main() {
  exitCode = Verification(Directory.current.path, stderr).run();
}
