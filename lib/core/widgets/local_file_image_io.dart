import 'dart:io';

import 'package:flutter/material.dart';

Widget? buildLocalFileImage({
  required String path,
  required BoxFit fit,
  ImageErrorWidgetBuilder? errorBuilder,
}) {
  if (!File(path).existsSync()) return null;
  return Image.file(
    File(path),
    fit: fit,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: errorBuilder,
  );
}
