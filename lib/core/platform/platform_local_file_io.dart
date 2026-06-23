import 'dart:io';

bool platformLocalFileExists(String? path) {
  if (path == null || path.isEmpty) return false;
  return File(path).existsSync();
}
