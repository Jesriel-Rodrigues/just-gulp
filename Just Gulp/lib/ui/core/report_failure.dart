import 'package:flutter/foundation.dart';

/// Logs an error the person has already been told about.
void reportFailure(Object error, StackTrace stack) =>
    debugPrint('$error\n$stack');
